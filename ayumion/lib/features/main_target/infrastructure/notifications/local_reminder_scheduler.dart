import 'dart:async';

import 'package:ayumion/features/main_target/domain/models/reminder_command.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

const String _reminderCategory = 'reminder';

/// 次の1件を端末のローカル通知として予約する。
///
/// 完了ボタンは画面を開く。記録はアプリ本体のデータベースへ書くため、
/// 別の isolate では扱わない。
final class LocalReminderScheduler implements ReminderScheduler {
  LocalReminderScheduler({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  String _startLabel = 'Start';
  String _completeLabel = 'Complete';
  String _channelName = 'Reminders';
  String _channelDescription = 'A nudge before the next action.';
  void Function(ReminderCommand command)? _onCommand;
  bool _ready = false;
  bool _unavailable = false;
  bool _timeZonesReady = false;

  @override
  void useLabels({
    required String start,
    required String complete,
    required String channelName,
    required String channelDescription,
  }) {
    _startLabel = start;
    _completeLabel = complete;
    _channelName = channelName;
    _channelDescription = channelDescription;
  }

  @override
  void setOnCommand(void Function(ReminderCommand command)? onCommand) {
    _onCommand = onCommand;
  }

  @override
  Future<void> replace(List<ReminderDispatch> pending) async {
    if (!await _ensureReady()) {
      return;
    }
    if (!await _allowed()) {
      unawaited(_askThen(pending));
      return;
    }
    await _flush(pending);
  }

  Future<void> _askThen(List<ReminderDispatch> pending) async {
    final bool granted = await _requestPermission();
    if (!granted) {
      return;
    }
    await _flush(pending);
  }

  Future<bool> _ensureReady() async {
    if (_unavailable) {
      return false;
    }
    if (_ready) {
      return true;
    }
    try {
      _prepareTimeZones();
      final bool? initialized = await _plugin.initialize(
        settings: _settings(),
        onDidReceiveNotificationResponse: _onResponse,
      );
      if (initialized == false) {
        _unavailable = true;
        return false;
      }
      _ready = true;
      await _deliverLaunchResponse();
      return true;
    } catch (_) {
      _unavailable = true;
      return false;
    }
  }

  void _prepareTimeZones() {
    if (_timeZonesReady) {
      return;
    }
    tzdata.initializeTimeZones();
    _timeZonesReady = true;
  }

  InitializationSettings _settings() {
    final DarwinInitializationSettings darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
      notificationCategories: <DarwinNotificationCategory>[
        DarwinNotificationCategory(
          _reminderCategory,
          actions: <DarwinNotificationAction>[
            DarwinNotificationAction.plain(
              reminderStartActionId,
              _startLabel,
              options: <DarwinNotificationActionOption>{
                DarwinNotificationActionOption.foreground,
              },
            ),
            DarwinNotificationAction.plain(
              reminderCompleteActionId,
              _completeLabel,
              options: <DarwinNotificationActionOption>{
                DarwinNotificationActionOption.foreground,
              },
            ),
          ],
        ),
      ],
    );
    return InitializationSettings(
      android: const AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: darwin,
      macOS: darwin,
    );
  }

  Future<void> _deliverLaunchResponse() async {
    final NotificationAppLaunchDetails? details = await _plugin
        .getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) {
      return;
    }
    final NotificationResponse? response = details.notificationResponse;
    if (response == null) {
      return;
    }
    _onResponse(response);
  }

  void _onResponse(NotificationResponse response) {
    final ReminderCommand? command = reminderCommandFrom(
      actionId: response.actionId,
      payload: response.payload,
    );
    if (command == null) {
      return;
    }
    _onCommand?.call(command);
  }

  Future<bool> _allowed() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return !kIsWeb;
    }
    final AndroidFlutterLocalNotificationsPlugin? android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.areNotificationsEnabled() ?? false;
  }

  Future<bool> _requestPermission() async {
    if (kIsWeb) {
      return false;
    }
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final bool? granted = await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission();
        return granted ?? false;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final bool? granted = await _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, badge: true, sound: true);
        return granted ?? false;
      }
      if (defaultTargetPlatform == TargetPlatform.macOS) {
        final bool? granted = await _plugin
            .resolvePlatformSpecificImplementation<
              MacOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, badge: true, sound: true);
        return granted ?? false;
      }
    } catch (_) {
      return false;
    }
    return false;
  }

  Future<void> _flush(List<ReminderDispatch> pending) async {
    try {
      await _plugin.cancelAllPendingNotifications();
    } catch (_) {
      return;
    }
    final AndroidScheduleMode mode = await _scheduleMode();
    for (final ReminderDispatch item in pending) {
      await _schedule(item, mode);
    }
  }

  Future<AndroidScheduleMode> _scheduleMode() async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return AndroidScheduleMode.exactAllowWhileIdle;
    }
    try {
      final bool? exact = await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.canScheduleExactNotifications();
      if (exact == false) {
        return AndroidScheduleMode.inexactAllowWhileIdle;
      }
    } catch (_) {
      return AndroidScheduleMode.inexactAllowWhileIdle;
    }
    return AndroidScheduleMode.exactAllowWhileIdle;
  }

  Future<void> _schedule(
    ReminderDispatch item,
    AndroidScheduleMode mode,
  ) async {
    try {
      await _plugin.zonedSchedule(
        id: item.notificationId,
        title: item.title,
        body: item.body,
        scheduledDate: _utc(item.notifyAt),
        notificationDetails: _details(),
        androidScheduleMode: mode,
        payload: item.payload,
      );
    } catch (_) {
      if (mode == AndroidScheduleMode.inexactAllowWhileIdle) {
        return;
      }
      try {
        await _plugin.zonedSchedule(
          id: item.notificationId,
          title: item.title,
          body: item.body,
          scheduledDate: _utc(item.notifyAt),
          notificationDetails: _details(),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: item.payload,
        );
      } catch (_) {
        // 過去の時刻や未対応の端末では、その1件だけ飛ばす。
      }
    }
  }

  tz.TZDateTime _utc(DateTime notifyAt) {
    final DateTime utc = notifyAt.toUtc();
    return tz.TZDateTime.fromMillisecondsSinceEpoch(
      tz.UTC,
      utc.millisecondsSinceEpoch,
    );
  }

  NotificationDetails _details() {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'reminders',
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
        actions: <AndroidNotificationAction>[
          AndroidNotificationAction(
            reminderStartActionId,
            _startLabel,
            showsUserInterface: true,
            cancelNotification: true,
          ),
          AndroidNotificationAction(
            reminderCompleteActionId,
            _completeLabel,
            showsUserInterface: true,
            cancelNotification: true,
          ),
        ],
      ),
      iOS: const DarwinNotificationDetails(
        categoryIdentifier: _reminderCategory,
      ),
      macOS: const DarwinNotificationDetails(
        categoryIdentifier: _reminderCategory,
      ),
    );
  }
}

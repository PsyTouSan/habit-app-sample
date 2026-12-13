import 'package:flutter/services.dart';

/// 実行中画面を見ているとき、予定の長さに達した合図。
abstract interface class RunningTimerFeedback {
  Future<void> play();

  Future<void> stop();
}

const MethodChannel _runningTimerFeedbackChannel = MethodChannel(
  'ayumion/running_timer_feedback',
);

/// バイブレーションとシステムの警報音を、それぞれ1回鳴らす。
final class SystemRunningTimerFeedback implements RunningTimerFeedback {
  const SystemRunningTimerFeedback();

  @override
  Future<void> play() async {
    try {
      await _runningTimerFeedbackChannel.invokeMethod<void>('play');
    } on MissingPluginException {
      await HapticFeedback.vibrate();
      await SystemSound.play(SystemSoundType.alert);
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _runningTimerFeedbackChannel.invokeMethod<void>('stop');
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }
}

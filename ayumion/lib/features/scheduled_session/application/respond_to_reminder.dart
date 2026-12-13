import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/repository/main_target_repository.dart';
import 'package:ayumion/features/scheduled_session/application/execute_session.dart';
import 'package:ayumion/features/scheduled_session/domain/models/scheduled_session.dart';
import 'package:ayumion/features/user/domain/models/user.dart';
import 'package:ayumion/features/user/domain/repository/user_repository.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';

/// 通知のタップで着手し、通知の完了ボタンでその予定日を完了にする。
final class RespondToReminder {
  const RespondToReminder(this._users, this._targets, this._execute);

  final UserRepository _users;
  final MainTargetRepository _targets;
  final ExecuteSession _execute;

  /// 着手した予定の識別子。対象が無い、または完了済みなら null。
  Future<int?> open({
    required int actionId,
    required CalendarDate executedOn,
  }) async {
    final _Located? located = await _locate(actionId);
    if (located == null) {
      return null;
    }
    try {
      final ScheduledSession session = await _execute.start(
        mainTargetId: located.target.id,
        sectionId: located.section.id,
        executedOn: executedOn,
      );
      return session.id;
    } on SessionCommandException {
      return null;
    }
  }

  /// その予定日を、通知経路の完了にする。行が無ければ作る。
  Future<void> complete({
    required int actionId,
    required CalendarDate executedOn,
    required DateTime nowUtc,
    required Duration utcOffset,
  }) async {
    final _Located? located = await _locate(actionId);
    if (located == null) {
      return;
    }
    await _execute.completeOccurrence(
      mainTargetId: located.target.id,
      sectionId: located.section.id,
      executedOn: executedOn,
      nowUtc: nowUtc,
      utcOffset: utcOffset,
      path: ActionCompletionPath.notification,
    );
  }

  Future<_Located?> _locate(int actionId) async {
    final User user = await _users.ensureCurrent();
    final List<MainTarget> targets = await _targets.findByUserId(user.id);
    for (final MainTarget target in targets) {
      for (final Section section in target.sections) {
        if (section.action.id == actionId) {
          return _Located(target, section);
        }
      }
    }
    return null;
  }
}

final class _Located {
  const _Located(this.target, this.section);

  final MainTarget target;
  final Section section;
}

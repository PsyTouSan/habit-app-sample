import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'scheduled_session.freezed.dart';

/// 実行すべき1回分。完了後はメインターゲットを消しても残せる。
@freezed
class ScheduledSession with _$ScheduledSession {
  ScheduledSession({
    required int id,
    required int userId,
    required int? sectionId,
    required int? actionId,
    required this.definition,
    required this.executedOn,
    this.startTime,
    this.completionTime,
    required this.status,
    this.completionPath,
  }) : id = requirePositiveId(id, '予定アクションID'),
       userId = requirePositiveId(userId, 'ユーザID'),
       sectionId = _linkedId(sectionId, '区間ID'),
       actionId = _linkedId(actionId, 'アクションID') {
    if ((this.sectionId == null) != (this.actionId == null)) {
      throw DomainInvariantException('区間とアクションの参照は、両方残すか両方外します。');
    }
    if (status != ScheduledActionStatus.completed && this.sectionId == null) {
      throw DomainInvariantException('未完了の予定は、区間とアクションを参照します。');
    }
    if (status == ScheduledActionStatus.completed) {
      if (completionPath == null) {
        throw DomainInvariantException('完了した予定には完了経路が必要です。');
      }
    } else if (completionPath != null) {
      throw DomainInvariantException('完了経路は、完了した予定にだけ付きます。');
    }
    _validateTimes();
  }

  @override
  final int id;

  @override
  final int userId;

  @override
  final int? sectionId;

  @override
  final int? actionId;

  @override
  final ActionDefinition definition;

  @override
  final CalendarDate executedOn;

  @override
  final ClockTime? startTime;

  @override
  final ClockTime? completionTime;

  @override
  final ScheduledActionStatus status;

  @override
  final ActionCompletionPath? completionPath;

  static int? _linkedId(int? id, String label) {
    if (id == null) {
      return null;
    }
    return requirePositiveId(id, label);
  }

  void _validateTimes() {
    final ActionTimeRange? range = definition.timeRange;
    if (range == null) {
      if (startTime != null || completionTime != null) {
        throw DomainInvariantException('文章だけのアクションの予定に、開始時刻と完了時刻は付きません。');
      }
      return;
    }
    if (startTime != range.start || completionTime != range.end) {
      throw DomainInvariantException('予定の開始時刻と完了時刻は、その回の定義と一致させます。');
    }
  }
}

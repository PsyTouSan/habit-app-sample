import 'package:ayumion/features/main_target/domain/models/action.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/models/sub_target.dart';
import 'package:ayumion/features/main_target/domain/repository/main_target_repository.dart';
import 'package:ayumion/features/main_target/domain/services/section_layout.dart';
import 'package:ayumion/features/user/domain/models/user.dart';
import 'package:ayumion/features/user/domain/repository/user_repository.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';

/// 朝の運動の見本が持つ目指す姿。同じ姿が既にあれば、見本は足さない。
const String morningExerciseVision = '毎朝運動できる習慣を身に着けた自分';

/// 朝の運動を3段にしたメインターゲット。頻度はすべて1日。
///
/// 目指す姿を書いていないサブターゲットは空のままにする。
/// 段1と段2だけ、開始の30分前に通知する。
/// 識別子を省略すると、空の保存先に入れるときの 1 から始まる。
MainTarget morningExerciseMainTarget({
  int id = 1,
  int userId = 1,
  int firstSubTargetId = 1,
  int firstSectionId = 1,
  int firstActionId = 1,
}) {
  return composeMainTarget(
    id: id,
    userId: userId,
    vision: morningExerciseVision,
    subTargets: <SubTarget>[
      SubTarget(id: firstSubTargetId, goalConsecutiveCount: 5),
      SubTarget(id: firstSubTargetId + 1, goalConsecutiveCount: 5),
    ],
    sectionsInStageOrder: <SectionDraft>[
      SectionDraft(
        sectionId: firstSectionId,
        action: _walk(
          id: firstActionId,
          content: '毎朝5分歩く',
          endMinute: 5,
          startOn: CalendarDate(year: 2026, month: 1, day: 1),
          remindLeadMinutes: 30,
        ),
      ),
      SectionDraft(
        sectionId: firstSectionId + 1,
        action: _walk(
          id: firstActionId + 1,
          content: '毎朝10分歩く',
          endMinute: 10,
          startOn: CalendarDate(year: 2026, month: 1, day: 6),
          remindLeadMinutes: 30,
        ),
      ),
      SectionDraft(
        sectionId: firstSectionId + 2,
        goalConsecutiveCount: 10,
        action: _walk(
          id: firstActionId + 2,
          content: '毎朝20分歩く',
          endMinute: 20,
          startOn: CalendarDate(year: 2026, month: 1, day: 11),
        ),
      ),
    ],
  );
}

Action _walk({
  required int id,
  required String content,
  required int endMinute,
  required CalendarDate startOn,
  int? remindLeadMinutes,
}) {
  final bool reminds = remindLeadMinutes != null;
  return Action(
    id: id,
    startOn: startOn,
    definition: ActionDefinition(
      startCondition: StartCondition(time: ClockTime(hour: 6, minute: 0)),
      completionCondition: CompletionCondition(
        time: ClockTime(hour: 6, minute: endMinute),
      ),
      interval: ActionInterval(days: 1),
      content: content,
      notificationEnabled: reminds,
      remindLeadTime: reminds
          ? RemindLeadTime(minutes: remindLeadMinutes)
          : null,
    ),
  );
}

/// デバッグ起動で、朝の運動の見本が無ければ保存する。
///
/// 同じ目指す姿が既にあれば、内容も識別子も変えない。
final class EnsureDebugMorningExercise {
  const EnsureDebugMorningExercise(this._users, this._targets);

  final UserRepository _users;
  final MainTargetRepository _targets;

  Future<void> execute() async {
    final User user = await _users.ensureCurrent();
    final List<MainTarget> existing = await _targets.findByUserId(user.id);
    if (_alreadyStored(existing)) {
      return;
    }
    await _targets.save(
      morningExerciseMainTarget(
        id: _nextId(existing.map((MainTarget target) => target.id)),
        userId: user.id,
        firstSubTargetId: _nextId(
          existing.expand(
            (MainTarget target) =>
                target.subTargets.map((SubTarget subTarget) => subTarget.id),
          ),
        ),
        firstSectionId: _nextId(
          existing.expand(
            (MainTarget target) =>
                target.sections.map((Section section) => section.id),
          ),
        ),
        firstActionId: _nextId(
          existing.expand(
            (MainTarget target) =>
                target.sections.map((Section section) => section.action.id),
          ),
        ),
      ),
    );
  }
}

bool _alreadyStored(List<MainTarget> existing) {
  for (final MainTarget target in existing) {
    if (target.vision == morningExerciseVision) {
      return true;
    }
  }
  return false;
}

int _nextId(Iterable<int> ids) {
  var maxId = 0;
  for (final int id in ids) {
    if (id > maxId) {
      maxId = id;
    }
  }
  return maxId + 1;
}

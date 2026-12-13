import 'package:ayumion/features/main_target/index.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';

CalendarDate sampleDate() => CalendarDate(year: 2026, month: 10, day: 15);

ClockTime clock(int hour, [int minute = 0]) =>
    ClockTime(hour: hour, minute: minute);

ActionDefinition timedDefinition({
  ClockTime? start,
  ClockTime? end,
  bool notificationEnabled = false,
  RemindLeadTime? remindLeadTime,
  ClockTime? notificationTime,
  String? startText,
  String? endText,
  String? place = '机',
}) {
  return ActionDefinition(
    startCondition: StartCondition(time: start ?? clock(9), text: startText),
    completionCondition: CompletionCondition(
      time: end ?? clock(9, 30),
      text: endText,
    ),
    place: place,
    interval: ActionInterval(),
    content: '1ページ読む',
    notificationEnabled: notificationEnabled,
    remindLeadTime: remindLeadTime,
    notificationTime: notificationTime,
  );
}

ActionDefinition textDefinition({
  bool notificationEnabled = false,
  ClockTime? notificationTime,
}) {
  return ActionDefinition(
    startCondition: StartCondition(text: '家を出たら'),
    completionCondition: CompletionCondition(text: '角まで歩いたら'),
    interval: ActionInterval(),
    content: '角まで歩く',
    notificationEnabled: notificationEnabled,
    notificationTime: notificationTime,
  );
}

Action sampleAction({
  int id = 1,
  ActionDefinition? definition,
  ReminderNotification? reminder,
}) {
  return Action(
    id: id,
    startOn: sampleDate(),
    definition: definition ?? timedDefinition(),
    reminder: reminder,
  );
}

Section sampleFinalSection({
  int id = 1,
  int stage = 1,
  int actionId = 1,
  ActionDefinition? definition,
  TargetStatus status = TargetStatus.inProgress,
  int lowestStageReliefCount = 0,
  ReminderNotification? reminder,
}) {
  return Section.towardMainTarget(
    id: id,
    stage: Stage(value: stage),
    action: sampleAction(
      id: actionId,
      definition: definition,
      reminder: reminder,
    ),
    lowestStageReliefCount: lowestStageReliefCount,
    status: status,
  );
}

MainTarget sampleMainTarget({
  List<SubTarget>? subTargets,
  List<Section>? sections,
}) {
  final List<SubTarget> targets = subTargets ?? <SubTarget>[];
  return MainTarget(
    id: 1,
    userId: 1,
    vision: '毎日読む',
    subTargets: targets,
    sections: sections ?? <Section>[sampleFinalSection()],
    status: TargetStatus.inProgress,
  );
}

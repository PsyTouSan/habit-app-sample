import 'package:ayumion/features/main_target/domain/models/action.dart';
import 'package:ayumion/features/main_target/domain/models/goal_consecutive_count.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/models/sub_target.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';

/// 段の順に並べた区間の材料。最後の1件がメインターゲットへ向かう区間。
final class SectionDraft {
  const SectionDraft({
    required this.sectionId,
    required this.action,
    this.goalConsecutiveCount = defaultGoalConsecutiveCount,
  });

  final int sectionId;
  final Action action;

  /// 最終区間の目標連続回数。途中区間では使わない。
  final int goalConsecutiveCount;
}

/// サブターゲットの並びから区間を組む。段1だけを進行中にする。
MainTarget composeMainTarget({
  required int id,
  required int userId,
  required String vision,
  required List<SubTarget> subTargets,
  required List<SectionDraft> sectionsInStageOrder,
  TargetStatus status = TargetStatus.inProgress,
}) {
  if (sectionsInStageOrder.length != subTargets.length + 1) {
    throw DomainInvariantException('区間の数は、サブターゲットの数より1つ多くなければなりません。');
  }
  final List<Section> sections = <Section>[];
  for (var index = 0; index < sectionsInStageOrder.length; index++) {
    final SectionDraft draft = sectionsInStageOrder[index];
    final Stage stage = Stage(value: index + 1);
    final TargetStatus sectionStatus = index == 0
        ? TargetStatus.inProgress
        : TargetStatus.incomplete;
    final bool isFinal = index == subTargets.length;
    sections.add(
      isFinal
          ? Section.towardMainTarget(
              id: draft.sectionId,
              stage: stage,
              goalConsecutiveCount: draft.goalConsecutiveCount,
              action: draft.action,
              status: sectionStatus,
            )
          : Section.towardSubTarget(
              id: draft.sectionId,
              stage: stage,
              destinationSubTargetId: subTargets[index].id,
              action: draft.action,
              status: sectionStatus,
            ),
    );
  }
  return MainTarget(
    id: id,
    userId: userId,
    vision: vision,
    subTargets: subTargets,
    sections: sections,
    status: status,
  );
}

/// 途中区間の N はサブターゲット、最終区間の N は区間が持つ。
int goalConsecutiveCountOf(MainTarget target, Section section) {
  if (section.isFinal) {
    return section.goalConsecutiveCount!;
  }
  for (final SubTarget subTarget in target.subTargets) {
    if (subTarget.id == section.destinationSubTargetId) {
      return subTarget.goalConsecutiveCount;
    }
  }
  throw DomainInvariantException('到達先のサブターゲットが見つかりません。');
}

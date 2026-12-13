import 'package:ayumion/features/main_target/domain/models/reminder_notification.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/models/sub_target.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'main_target.freezed.dart';

/// 習慣化したい最終的な目標。区間の数はサブターゲットの数より1つ多い。
@freezed
class MainTarget with _$MainTarget {
  MainTarget({
    required int id,
    required int userId,
    required String vision,
    required List<SubTarget> subTargets,
    required List<Section> sections,
    required this.status,
  }) : id = requirePositiveId(id, 'メインターゲットID'),
       userId = requirePositiveId(userId, 'ユーザID'),
       vision = requireText(vision, '目指す姿'),
       subTargets = List<SubTarget>.unmodifiable(subTargets),
       sections = List<Section>.unmodifiable(sections) {
    _validateComposition(this.subTargets, this.sections);
  }

  @override
  final int id;

  @override
  final int userId;

  @override
  final String vision;

  @override
  final List<SubTarget> subTargets;

  @override
  final List<Section> sections;

  @override
  final TargetStatus status;
}

void _validateComposition(List<SubTarget> subTargets, List<Section> sections) {
  if (sections.length != subTargets.length + 1) {
    throw DomainInvariantException('区間の数は、サブターゲットの数より1つ多くなければなりません。');
  }

  final Set<int> subTargetIds = <int>{};
  for (final SubTarget subTarget in subTargets) {
    if (!subTargetIds.add(subTarget.id)) {
      throw DomainInvariantException('サブターゲットIDは重複できません。');
    }
  }

  final Set<int> stages = <int>{};
  final Set<int> sectionIds = <int>{};
  final Set<int> actionIds = <int>{};
  final Set<int> reminderIds = <int>{};
  final Set<int> destinations = <int>{};
  Section? finalSection;
  var inProgressCount = 0;

  for (final Section section in sections) {
    if (!sectionIds.add(section.id)) {
      throw DomainInvariantException('区間IDは重複できません。');
    }
    if (!stages.add(section.stage.value)) {
      throw DomainInvariantException('同じメインターゲットの中で、段は重複できません。');
    }
    if (!actionIds.add(section.action.id)) {
      throw DomainInvariantException('アクションIDは重複できません。');
    }
    final ReminderNotification? reminder = section.action.reminder;
    if (reminder != null && !reminderIds.add(reminder.id)) {
      throw DomainInvariantException('リマインダー通知IDは重複できません。');
    }
    if (section.status == TargetStatus.inProgress) {
      inProgressCount += 1;
    }
    if (section.destinationSubTargetId == null) {
      if (finalSection != null) {
        throw DomainInvariantException('メインターゲットへ向かう最終区間は1つです。');
      }
      finalSection = section;
    } else if (!destinations.add(section.destinationSubTargetId!)) {
      throw DomainInvariantException('1つのサブターゲットを、複数の区間の到達先にはできません。');
    }
  }

  if (inProgressCount > 1) {
    throw DomainInvariantException('進行中の区間は1つまでです。');
  }

  final Set<int> expectedStages = <int>{
    for (var stage = 1; stage <= sections.length; stage++) stage,
  };
  if (stages.length != expectedStages.length ||
      !stages.containsAll(expectedStages)) {
    throw DomainInvariantException('段は1から区間の数まで、欠けなく並びます。');
  }

  if (finalSection == null || finalSection.stage.value != sections.length) {
    throw DomainInvariantException('最も大きい段が、メインターゲットへ向かう最終区間です。');
  }

  if (destinations.length != subTargetIds.length ||
      !destinations.containsAll(subTargetIds)) {
    throw DomainInvariantException('各サブターゲットは、ちょうど1つの区間の到達先です。');
  }
}

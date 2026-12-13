import 'package:ayumion/features/main_target/domain/services/relief_suggester.dart';
import 'package:ayumion/features/scheduled_session/application/apply_due_relief.dart';
import 'package:ayumion/l10n/app_localizations.dart';
import 'package:ayumion/shared/domain/action_definition.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

/// シートを閉じたあと、編集画面へ渡す未保存の案。
final class ReliefPromptChoice {
  const ReliefPromptChoice.review(this.draft);

  final ActionDefinition? draft;
}

/// 区間の救済が2回以上になったときに出す、穏やかな提案。
Future<ReliefPromptChoice?> showReliefPromptSheet({
  required BuildContext context,
  required ReliefPrompt prompt,
}) {
  return showModalBottomSheet<ReliefPromptChoice>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext context) {
      return ReliefPromptSheet(prompt: prompt);
    },
  );
}

class ReliefPromptSheet extends HookWidget {
  const ReliefPromptSheet({required this.prompt, super.key});

  final ReliefPrompt prompt;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final ValueNotifier<int> selected = useState(0);
    final List<ReliefAdjustment> adjustments = prompt.adjustments;
    final int selectedIndex = adjustments.isEmpty
        ? 0
        : selected.value.clamp(0, adjustments.length - 1);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        key: const ValueKey<String>('relief-sheet'),
        padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.secondaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(12),
                  child: Icon(Icons.eco, color: colors.secondary, size: 28),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.reliefPromptTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.reliefPromptBody,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
            if (adjustments.isNotEmpty) ...<Widget>[
              const SizedBox(height: 20),
              Text(
                l10n.reliefPromptPlans,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              for (
                var index = 0;
                index < adjustments.length;
                index++
              ) ...<Widget>[
                _AdjustmentCard(
                  adjustment: adjustments[index],
                  selected: index == selectedIndex,
                  recommended: index == 0,
                  onTap: () => selected.value = index,
                ),
                if (index != adjustments.length - 1) const SizedBox(height: 8),
              ],
            ],
            const SizedBox(height: 20),
            FilledButton.icon(
              key: const ValueKey<String>('relief-review'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () {
                final ActionDefinition? draft = adjustments.isEmpty
                    ? null
                    : adjustments[selectedIndex].draft;
                Navigator.of(context).pop(ReliefPromptChoice.review(draft));
              },
              icon: const Icon(Icons.edit_outlined),
              label: Text(l10n.reliefReviewSelected),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              key: const ValueKey<String>('relief-keep'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.reliefKeepCurrent),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdjustmentCard extends StatelessWidget {
  const _AdjustmentCard({
    required this.adjustment,
    required this.selected,
    required this.recommended,
    required this.onTap,
  });

  final ReliefAdjustment adjustment;
  final bool selected;
  final bool recommended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool shorter = adjustment.kind == ReliefAdjustmentKind.shorterTime;
    final String title = shorter
        ? l10n.reliefShorterTimeTitle
        : l10n.reliefSlowerPaceTitle;
    final String body = shorter
        ? l10n.reliefShorterTimeBody
        : l10n.reliefSlowerPaceBody;
    return Material(
      color: selected ? colors.primaryContainer : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? colors.primary : colors.outlineVariant,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        key: ValueKey<String>('relief-option-${adjustment.kind.name}'),
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: selected ? colors.primary : colors.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text(
                      body,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (recommended) ...<Widget>[
                const SizedBox(width: 8),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Text(
                      l10n.reliefRecommended,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.onSecondaryContainer,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

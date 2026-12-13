import 'package:ayumion/features/main_target/application/setup_input.dart';
import 'package:ayumion/features/main_target/presentation/widgets/setup/setup_flow.dart';
import 'package:ayumion/l10n/app_localizations.dart';
import 'package:ayumion/shared/domain/clock_time.dart';
import 'package:flutter/material.dart';

/// 別のメインターゲットと時刻が近いときの案内。了承すれば、その時刻のまま残せる。
class SetupOverlapNotice extends StatelessWidget {
  const SetupOverlapNotice({
    required this.overlap,
    required this.onCandidate,
    required this.onKeep,
    this.noticeKey = const ValueKey<String>('setup-overlap'),
    this.keepKey = const ValueKey<String>('setup-keep-overlap'),
    super.key,
  });

  final ActionOverlapNotice overlap;
  final ValueChanged<ClockTime> onCandidate;
  final VoidCallback onKeep;
  final Key noticeKey;
  final Key keepKey;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final bool light = theme.brightness == Brightness.light;
    final Color background = Color.alphaBlend(
      colors.secondary.withValues(alpha: light ? 0.28 : 0.38),
      colors.surface,
    );
    final Color foreground = colors.onSurface;
    final String name = overlap.otherName.trim().isEmpty
        ? l10n.setupUnnamedSubTarget
        : overlap.otherName.trim();

    return Material(
      key: noticeKey,
      color: background,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.warning_amber_rounded, color: colors.secondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.setupOverlapTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n.setupOverlapBody(
                name,
                formatClock(overlap.otherStart),
                formatClock(overlap.otherEnd),
              ),
              style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (
                  var index = 0;
                  index < overlap.candidateStarts.length;
                  index++
                )
                  OutlinedButton(
                    key: ValueKey<String>('schedule-candidate-$index'),
                    onPressed: () =>
                        onCandidate(overlap.candidateStarts[index]),
                    child: Text(
                      l10n.setupCandidateButton(
                        formatClock(overlap.candidateStarts[index]),
                      ),
                    ),
                  ),
                OutlinedButton(
                  key: keepKey,
                  onPressed: onKeep,
                  child: Text(l10n.setupKeepSchedule),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

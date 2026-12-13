import 'package:ayumion/features/main_target/application/home_board.dart';
import 'package:ayumion/l10n/app_localizations.dart';
import 'package:ayumion/shared/domain/target_status.dart';
import 'package:flutter/material.dart';

/// メインターゲット詳細の現在状況。行を開くと、その区間のアクションを編集する。
class DetailTargetList extends StatelessWidget {
  const DetailTargetList({required this.rows, required this.onOpen, super.key});

  final List<SubTargetRow> rows;
  final ValueChanged<SubTargetRow> onOpen;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (rows.isEmpty) {
      return Center(child: Text(l10n.detailEmptySubTargets));
    }
    return ListView.separated(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 16),
      itemCount: rows.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (BuildContext context, int index) {
        final SubTargetRow row = rows[index];
        return _TargetTile(row: row, onOpen: () => onOpen(row));
      },
    );
  }
}

class _TargetTile extends StatelessWidget {
  const _TargetTile({required this.row, required this.onOpen});

  final SubTargetRow row;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final _RowAccent accent = _accentOf(row.status, colors);
    final String? vision = row.vision?.trim();
    final String heading = vision == null || vision.isEmpty
        ? row.actionContent
        : vision;
    return Card(
      elevation: 0,
      color: accent.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accent.border, width: accent.borderWidth),
      ),
      child: ListTile(
        key: ValueKey<String>(
          row.isMainTarget
              ? 'detail-main-target-${row.id}'
              : 'detail-sub-target-${row.id}',
        ),
        onTap: onOpen,
        leading: Icon(accent.icon, color: accent.foreground),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (row.isMainTarget) ...<Widget>[
              Text(
                l10n.detailMainTargetStep,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: accent.foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
            ],
            Text(heading, maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
        subtitle: Text.rich(
          TextSpan(
            children: <InlineSpan>[
              TextSpan(
                text: '${l10n.setupGoalStreak(row.goalConsecutiveCount)} · ',
              ),
              TextSpan(
                text: accent.status(l10n),
                style: TextStyle(
                  color: accent.foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _RowAccent {
  const _RowAccent({
    required this.icon,
    required this.foreground,
    required this.border,
    required this.background,
    required this.borderWidth,
    required this.status,
  });

  final IconData icon;
  final Color foreground;
  final Color border;
  final Color background;
  final double borderWidth;
  final String Function(AppLocalizations l10n) status;
}

_RowAccent _accentOf(TargetStatus status, ColorScheme colors) {
  switch (status) {
    case TargetStatus.completed:
      return _RowAccent(
        icon: Icons.check_circle_outline,
        foreground: colors.primary,
        border: colors.primary,
        background: Color.alphaBlend(
          colors.primary.withValues(alpha: 0.08),
          colors.surfaceContainerLowest,
        ),
        borderWidth: 1.5,
        status: (AppLocalizations l10n) => l10n.detailSubTargetReached,
      );
    case TargetStatus.inProgress:
      return _RowAccent(
        icon: Icons.flag_outlined,
        foreground: colors.secondary,
        border: colors.secondary,
        background: Color.alphaBlend(
          colors.secondary.withValues(alpha: 0.08),
          colors.surfaceContainerLowest,
        ),
        borderWidth: 1.5,
        status: (AppLocalizations l10n) => l10n.detailSubTargetActive,
      );
    case TargetStatus.incomplete:
      return _RowAccent(
        icon: Icons.radio_button_unchecked,
        foreground: colors.onSurfaceVariant,
        border: colors.outlineVariant,
        background: colors.surfaceContainerLowest,
        borderWidth: 1,
        status: (AppLocalizations l10n) => l10n.detailSubTargetWaiting,
      );
  }
}

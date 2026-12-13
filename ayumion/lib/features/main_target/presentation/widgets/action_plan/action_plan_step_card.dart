import 'package:flutter/material.dart';

/// 段の番号を入れた角丸のバッジ。
class ActionPlanStepBadge extends StatelessWidget {
  const ActionPlanStepBadge({
    required this.number,
    required this.accent,
    this.filled = false,
    super.key,
  });

  final int number;
  final Color accent;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled ? accent : accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        number.toString().padLeft(2, '0'),
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: filled ? colors.onPrimary : accent,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// 「設定済み」「編集中」などの小さな状態表示。
class ActionPlanStatusChip extends StatelessWidget {
  const ActionPlanStatusChip({
    required this.label,
    required this.color,
    super.key,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 6,
          vertical: 2,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// 閉じたカードに並べる、条件の要約チップ。
class ActionPlanSummaryChip extends StatelessWidget {
  const ActionPlanSummaryChip({
    required this.label,
    required this.icon,
    super.key,
  });

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 8,
          vertical: 4,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 4),
            Text(label, style: theme.textTheme.labelMedium),
          ],
        ),
      ),
    );
  }
}

/// 1段ぶんのアクション設定カード。閉じると [summary]、開くと [body] を出す。
class ActionPlanStepCard extends StatelessWidget {
  const ActionPlanStepCard({
    required this.leading,
    required this.heading,
    required this.accent,
    required this.expanded,
    required this.onToggle,
    this.eyebrow,
    this.subtitle,
    this.summary,
    this.body,
    this.background,
    this.borderColor,
    this.borderWidth = 1,
    this.ribbon,
    this.onDelete,
    this.deleteTooltip,
    this.deleteKey,
    super.key,
  });

  final Widget leading;

  /// 見出しの上の1行。段の番号や状態チップを並べる。
  final Widget? eyebrow;
  final String heading;
  final String? subtitle;
  final Color accent;
  final bool expanded;
  final VoidCallback onToggle;
  final Widget? summary;
  final Widget? body;
  final Color? background;
  final Color? borderColor;
  final double borderWidth;

  /// カードの上辺に重ねる帯。
  final Widget? ribbon;

  /// 渡したときだけ、見出しの横にゴミ箱ボタンを出す。
  final VoidCallback? onDelete;
  final String? deleteTooltip;
  final Key? deleteKey;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final Widget? detail = expanded ? body : summary;

    final Widget card = DecoratedBox(
      decoration: BoxDecoration(
        color: background ?? colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: borderColor ?? colors.outlineVariant,
          width: borderWidth,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          16,
          ribbon == null ? 16 : 22,
          12,
          16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                leading,
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (eyebrow != null) ...<Widget>[
                        eyebrow!,
                        const SizedBox(height: 2),
                      ],
                      Text(
                        heading,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                if (onDelete != null)
                  IconButton(
                    key: deleteKey,
                    onPressed: onDelete,
                    tooltip: deleteTooltip,
                    visualDensity: VisualDensity.compact,
                    color: colors.error,
                    icon: const Icon(Icons.delete_outline),
                  ),
                IconButton(
                  onPressed: onToggle,
                  visualDensity: VisualDensity.compact,
                  color: accent,
                  icon: AnimatedRotation(
                    turns: expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(Icons.keyboard_arrow_down),
                  ),
                ),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: detail == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsetsDirectional.only(
                        top: 12,
                        end: 4,
                      ),
                      child: detail,
                    ),
            ),
          ],
        ),
      ),
    );

    if (ribbon == null) {
      return card;
    }
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        card,
        PositionedDirectional(start: 16, top: -12, child: ribbon!),
      ],
    );
  }
}

/// 最終ステップのカード上辺に重ねる帯。
class ActionPlanRibbon extends StatelessWidget {
  const ActionPlanRibbon({required this.label, required this.color, super.key});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 10,
          vertical: 4,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.star, size: 14, color: theme.colorScheme.onSecondary),
            const SizedBox(width: 4),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

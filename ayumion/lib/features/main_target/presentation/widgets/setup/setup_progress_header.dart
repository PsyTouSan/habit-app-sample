import 'package:ayumion/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// セットアップ共通のステップ表示と進捗バー。
class SetupProgressHeader extends StatelessWidget {
  const SetupProgressHeader({
    required this.current,
    required this.total,
    this.onBack,
    this.trailing,
    super.key,
  });

  final int current;
  final int total;
  final VoidCallback? onBack;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Color primary = theme.colorScheme.primary;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              if (onBack != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 4),
                  child: IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    onPressed: onBack,
                    icon: const BackButtonIcon(),
                  ),
                ),
              Expanded(
                child: Text(
                  l10n.setupStep(current, total),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (trailing != null)
                Text(
                  trailing!,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: current / total,
            minHeight: 6,
            borderRadius: BorderRadius.circular(99),
            color: primary,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
          ),
        ],
      ),
    );
  }
}

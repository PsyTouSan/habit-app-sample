import 'package:flutter/material.dart';

/// プルダウンの1件。見出しの下に短い種類名を出せる。
class SetupTargetOption {
  const SetupTargetOption(this.label, {this.caption});

  final String label;
  final String? caption;
}

/// セットアップで、編集対象を切り替えるメニュー。
class SetupTargetMenu extends StatelessWidget {
  const SetupTargetMenu({
    required this.label,
    required this.selected,
    required this.options,
    required this.onSelect,
    this.menuKey = const ValueKey<String>('setup-target-menu'),
    this.optionKeyPrefix = 'setup-target-option',
    super.key,
  });

  final String label;
  final String selected;
  final List<SetupTargetOption> options;
  final ValueChanged<int> onSelect;
  final Key menuKey;
  final String optionKeyPrefix;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final bool light = theme.brightness == Brightness.light;
    final Color background = Color.alphaBlend(
      colors.primary.withValues(alpha: light ? 0.14 : 0.28),
      colors.surface,
    );

    return MenuAnchor(
      alignmentOffset: const Offset(0, 4),
      menuChildren: <Widget>[
        for (var index = 0; index < options.length; index++)
          MenuItemButton(
            key: ValueKey<String>('$optionKeyPrefix-$index'),
            onPressed: () => onSelect(index),
            child: _OptionLabel(option: options[index]),
          ),
      ],
      builder:
          (BuildContext context, MenuController controller, Widget? child) {
            return Material(
              color: background,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: menuKey,
                onTap: () {
                  if (controller.isOpen) {
                    controller.close();
                  } else {
                    controller.open();
                  }
                },
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 12),
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.flag_outlined, color: colors.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              label,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(selected, style: theme.textTheme.titleMedium),
                          ],
                        ),
                      ),
                      Icon(Icons.keyboard_arrow_down, color: colors.primary),
                    ],
                  ),
                ),
              ),
            );
          },
    );
  }
}

class _OptionLabel extends StatelessWidget {
  const _OptionLabel({required this.option});

  final SetupTargetOption option;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String? caption = option.caption;
    if (caption == null) {
      return Text(option.label);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          caption,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(option.label),
      ],
    );
  }
}

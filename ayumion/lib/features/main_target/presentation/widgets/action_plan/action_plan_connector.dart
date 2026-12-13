import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

/// カード同士を下向きの矢印でつなぐ。
class ActionPlanConnector extends StatelessWidget {
  const ActionPlanConnector({super.key});

  @override
  Widget build(BuildContext context) {
    final Color color = Theme.of(
      context,
    ).colorScheme.primary.withValues(alpha: 0.6);
    return SizedBox(
      height: 32,
      child: Center(
        child: Icon(Symbols.arrow_cool_down, size: 28, color: color),
      ),
    );
  }
}

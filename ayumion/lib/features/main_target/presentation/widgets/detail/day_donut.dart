import 'dart:math' as math;

import 'package:flutter/material.dart';

/// その日の完了数 / 予定数を表す小さなドーナツ。
class DayDonut extends StatelessWidget {
  const DayDonut({required this.completed, required this.scheduled, super.key});

  final int completed;
  final int scheduled;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool hasSchedule = scheduled > 0;
    final bool complete = hasSchedule && completed >= scheduled;
    return CustomPaint(
      size: const Size(18, 18),
      painter: _DayDonutPainter(
        fraction: scheduled == 0 ? 0 : completed / scheduled,
        hasSchedule: hasSchedule,
        trackColor: colors.outlineVariant,
        fillColor: complete ? colors.primary : colors.secondary,
      ),
    );
  }
}

class _DayDonutPainter extends CustomPainter {
  const _DayDonutPainter({
    required this.fraction,
    required this.hasSchedule,
    required this.trackColor,
    required this.fillColor,
  });

  final double fraction;
  final bool hasSchedule;
  final Color trackColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = math.min(size.width, size.height) / 2 - 1.5;
    final Rect arc = Rect.fromCircle(center: center, radius: radius);
    final Paint track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = hasSchedule ? 3 : 2
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(arc, 0, math.pi * 2, false, track);
    if (!hasSchedule || fraction <= 0) {
      return;
    }
    final Paint fill = Paint()
      ..color = fillColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      arc,
      -math.pi / 2,
      math.pi * 2 * fraction.clamp(0, 1),
      false,
      fill,
    );
  }

  @override
  bool shouldRepaint(covariant _DayDonutPainter oldDelegate) {
    return oldDelegate.fraction != fraction ||
        oldDelegate.hasSchedule != hasSchedule ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.fillColor != fillColor;
  }
}

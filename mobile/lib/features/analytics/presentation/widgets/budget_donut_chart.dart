import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../domain/entities/budget_summary.dart';

/// Custom painted donut chart wrapped in [RepaintBoundary] for smooth 60fps
/// rendering without external charting package overhead.
class BudgetDonutChart extends StatelessWidget {
  const BudgetDonutChart({
    super.key,
    required this.categories,
    required this.centerTitle,
    required this.centerSubtitle,
    this.size = 190,
  });

  final List<CategoryBudgetItem> categories;
  final String centerTitle;
  final String centerSubtitle;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RepaintBoundary(
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size.square(size),
              painter: _DonutPainter(
                categories: categories,
                emptyTrackColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  centerTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  centerSubtitle,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.categories,
    required this.emptyTrackColor,
  });

  final List<CategoryBudgetItem> categories;
  final Color emptyTrackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final totalSpent =
        categories.fold<double>(0, (sum, item) => sum + item.spent);
    final strokeWidth = size.width * 0.14;
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: (size.width - strokeWidth) / 2,
    );

    final trackPaint = Paint()
      ..color = emptyTrackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);

    if (totalSpent <= 0) return;

    var startAngle = -math.pi / 2;
    const gap = 0.03;

    for (final item in categories) {
      if (item.spent <= 0) continue;
      final sweep = (item.spent / totalSpent) * math.pi * 2;
      final paint = Paint()
        ..color = item.category.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        rect,
        startAngle,
        math.max(0.02, sweep - gap),
        false,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.categories != categories ||
        oldDelegate.emptyTrackColor != emptyTrackColor;
  }
}

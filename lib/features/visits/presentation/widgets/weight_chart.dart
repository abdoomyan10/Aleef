import 'package:flutter/material.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_theme.dart';

class WeightChart extends StatelessWidget {
  const WeightChart({super.key, required this.weights, this.height = 160});

  final List<PatientWeight> weights;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (weights.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(AppTheme.spacingL),
        child: Text(ArStrings.emptyWeights),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: height,
          child: CustomPaint(
            painter: _WeightLinePainter(
              points: weights.map((w) => w.weightGrams / 1000.0).toList(),
              lineColor: Theme.of(context).colorScheme.primary,
              gridColor: Theme.of(context).dividerColor,
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ],
    );
  }
}

class _WeightLinePainter extends CustomPainter {
  _WeightLinePainter({required this.points, required this.lineColor, required this.gridColor});

  final List<double> points;
  final Color lineColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final minV = points.reduce((a, b) => a < b ? a : b);
    final maxV = points.reduce((a, b) => a > b ? a : b);
    final span = (maxV - minV).abs() < 0.01 ? 1.0 : (maxV - minV);

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final x = points.length == 1 ? size.width / 2 : size.width * i / (points.length - 1);
      final y = size.height - ((points[i] - minV) / span) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(path, linePaint);

    final dotPaint = Paint()..color = lineColor;
    for (var i = 0; i < points.length; i++) {
      final x = points.length == 1 ? size.width / 2 : size.width * i / (points.length - 1);
      final y = size.height - ((points[i] - minV) / span) * size.height;
      canvas.drawCircle(Offset(x, y), 3, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _WeightLinePainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.gridColor != gridColor;
  }
}

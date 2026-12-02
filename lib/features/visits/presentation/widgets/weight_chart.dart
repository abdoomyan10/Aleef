import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';

class WeightChart extends StatefulWidget {
  const WeightChart({super.key, required this.weights, this.height = 180});

  final List<PatientWeight> weights;
  final double height;

  @override
  State<WeightChart> createState() => _WeightChartState();
}

class _WeightChartState extends State<WeightChart> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    if (widget.weights.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(tokens.spacingL),
        child: Text(
          ArStrings.emptyWeights,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: tokens.textSecondary),
        ),
      );
    }
    final kgs = widget.weights.map((w) => w.weightGrams / 1000.0).toList();
    final selected = _selected;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: widget.height,
          child: GestureDetector(
            onTapDown: (d) {
              final box = context.findRenderObject() as RenderBox?;
              if (box == null) return;
              final width = box.size.width;
              final i = _indexForX(d.localPosition.dx, width, kgs.length);
              setState(() => _selected = i);
            },
            child: CustomPaint(
              painter: _WeightLinePainter(
                points: kgs,
                primary: tokens.primary,
                primaryLight: tokens.primaryLight,
                gridColor: tokens.outline.withValues(alpha: 0.5),
                selectedIndex: selected,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
        if (selected != null && selected >= 0 && selected < widget.weights.length) ...[
          SizedBox(height: tokens.spacingS),
          Text(
            '${ArStrings.weightKgLabel(kgs[selected])} · '
            '${DateFormat('yyyy-MM-dd').format(widget.weights[selected].measuredAt.toLocal())}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(color: tokens.primary),
          ),
        ],
      ],
    );
  }

  int _indexForX(double x, double width, int count) {
    if (count <= 1) return 0;
    final t = (x / width).clamp(0.0, 1.0);
    return (t * (count - 1)).round();
  }
}

class _WeightLinePainter extends CustomPainter {
  _WeightLinePainter({
    required this.points,
    required this.primary,
    required this.primaryLight,
    required this.gridColor,
    this.selectedIndex,
  });

  final List<double> points;
  final Color primary;
  final Color primaryLight;
  final Color gridColor;
  final int? selectedIndex;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final minV = points.reduce((a, b) => a < b ? a : b);
    final maxV = points.reduce((a, b) => a > b ? a : b);
    final span = (maxV - minV).abs() < 0.01 ? 1.0 : (maxV - minV);

    Offset pointAt(int i) {
      final x = points.length == 1 ? size.width / 2 : size.width * i / (points.length - 1);
      final y =
          size.height - ((points[i] - minV) / span) * (size.height * 0.85) - size.height * 0.05;
      return Offset(x, y);
    }

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final linePath = Path();
    final fillPath = Path();
    for (var i = 0; i < points.length; i++) {
      final p = pointAt(i);
      if (i == 0) {
        linePath.moveTo(p.dx, p.dy);
        fillPath.moveTo(p.dx, size.height);
        fillPath.lineTo(p.dx, p.dy);
      } else {
        linePath.lineTo(p.dx, p.dy);
        fillPath.lineTo(p.dx, p.dy);
      }
    }
    fillPath
      ..lineTo(pointAt(points.length - 1).dx, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [primary.withValues(alpha: 0.28), primary.withValues(alpha: 0.02)],
      ).createShader(Offset.zero & size);
    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..shader = LinearGradient(
        begin: AlignmentDirectional.centerStart,
        end: AlignmentDirectional.centerEnd,
        colors: [primary, primaryLight],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(linePath, linePaint);

    final dotPaint = Paint()..color = primary;
    for (var i = 0; i < points.length; i++) {
      final p = pointAt(i);
      final r = selectedIndex == i ? 5.0 : 3.0;
      canvas.drawCircle(p, r, dotPaint);
      if (selectedIndex == i) {
        canvas.drawCircle(
          p,
          r + 3,
          Paint()
            ..color = primary.withValues(alpha: 0.25)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WeightLinePainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.primary != primary ||
        oldDelegate.selectedIndex != selectedIndex;
  }
}

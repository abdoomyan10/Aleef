import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/soft_card.dart';
import '../../../../core/widgets/species_avatar.dart';
import '../cubit/owner_detail_cubit.dart';

class OwnerPatientGridCard extends StatelessWidget {
  const OwnerPatientGridCard({super.key, required this.vm, this.onTap});

  final OwnerPatientCardVm vm;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return SoftCard(
      onTap: onTap,
      padding: EdgeInsets.all(tokens.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Hero(
            tag: 'patient-avatar-${vm.patient.id}',
            child: SpeciesAvatar(speciesName: vm.speciesName, isEquine: vm.isEquine, size: 56.w),
          ),
          SizedBox(height: tokens.spacingS),
          Text(
            vm.patient.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleSmall,
            textAlign: TextAlign.center,
          ),
          Text(
            [vm.speciesName, if (vm.breedName != null) vm.breedName!].join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
          ),
          if (vm.ageLabel != null) ...[
            SizedBox(height: tokens.spacingXS),
            Text(
              vm.ageLabel!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: tokens.primary),
            ),
          ],
        ],
      ),
    );
  }
}

class AddPatientDashedCard extends StatelessWidget {
  const AddPatientDashedCard({super.key, required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Material(
      color: tokens.surface.withValues(alpha: 0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        child: CustomPaint(
          painter: _DashedBorderPainter(color: tokens.outline, radius: tokens.radiusCard),
          child: SizedBox(
            height: 140.h,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_rounded, color: tokens.primary),
                SizedBox(height: tokens.spacingS),
                Text(label, style: Theme.of(context).textTheme.labelLarge),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final rrect = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      const dash = 6.0;
      const gap = 4.0;
      while (distance < metric.length) {
        final next = (distance + dash).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_tokens.dart';

class PatientQuickActions extends StatelessWidget {
  const PatientQuickActions({
    super.key,
    required this.onVisit,
    required this.onAppointment,
    required this.onDispense,
    required this.onDose,
  });

  final VoidCallback onVisit;
  final VoidCallback onAppointment;
  final VoidCallback onDispense;
  final VoidCallback onDose;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final items = [
      (ArStrings.quickVisit, Icons.medical_services_rounded, onVisit),
      (ArStrings.quickAppointment, Icons.event_available_rounded, onAppointment),
      (ArStrings.quickDispense, Icons.medication_rounded, onDispense),
      (ArStrings.quickDose, Icons.calculate_rounded, onDose),
    ];
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: tokens.spacingL),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: tokens.spacingXS),
                child: _ActionButton(label: item.$1, icon: item.$2, onTap: item.$3),
              ),
            ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatefulWidget {
  const _ActionButton({required this.label, required this.icon, required this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: tokens.durationFast,
        child: Column(
          children: [
            Container(
              width: 56.w,
              height: 56.w,
              decoration: BoxDecoration(
                color: tokens.surfaceHigh,
                shape: BoxShape.circle,
                border: Border.all(color: tokens.outline.withValues(alpha: 0.6)),
              ),
              child: Icon(widget.icon, color: tokens.primary),
            ),
            SizedBox(height: tokens.spacingXS),
            Text(
              widget.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}

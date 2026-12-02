import 'package:flutter/material.dart';

import '../database/tables/app_enums.dart';
import '../l10n/ar_strings.dart';
import '../theme/app_tokens.dart';

/// Semantic status kinds for clinic UI chips.
enum AppStatusKind {
  scheduled,
  attended,
  completed,
  cancelled,
  noShow,
  emergency,
  expiring,
  expired,
  success,
  lowStock,
}

AppStatusKind appStatusFromAppointment(AppointmentStatus status) => switch (status) {
  AppointmentStatus.scheduled => AppStatusKind.scheduled,
  AppointmentStatus.attended => AppStatusKind.attended,
  AppointmentStatus.completed => AppStatusKind.completed,
  AppointmentStatus.cancelled => AppStatusKind.cancelled,
  AppointmentStatus.noShow => AppStatusKind.noShow,
};

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.kind, this.label});

  final AppStatusKind kind;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final resolved = _resolve(tokens);
    final text = label ?? resolved.label;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: tokens.spacingS, vertical: tokens.spacingXS),
      decoration: BoxDecoration(
        color: resolved.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(tokens.radiusPill),
        border: Border.all(color: resolved.color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(resolved.icon, size: 14, color: resolved.color),
          SizedBox(width: tokens.spacingXS),
          Text(
            text,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: resolved.color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  ({Color color, IconData icon, String label}) _resolve(AppTokens tokens) {
    return switch (kind) {
      AppStatusKind.scheduled => (
        color: tokens.primary,
        icon: Icons.event_available_outlined,
        label: ArStrings.statusScheduled,
      ),
      AppStatusKind.attended => (
        color: tokens.success,
        icon: Icons.check_circle_outline,
        label: ArStrings.statusAttended,
      ),
      AppStatusKind.completed => (
        color: tokens.textSecondary,
        icon: Icons.done_all,
        label: ArStrings.statusAttended,
      ),
      AppStatusKind.cancelled => (
        color: tokens.errorSoft,
        icon: Icons.cancel_outlined,
        label: ArStrings.statusCancelled,
      ),
      AppStatusKind.noShow => (
        color: tokens.warm,
        icon: Icons.person_off_outlined,
        label: ArStrings.statusNoShow,
      ),
      AppStatusKind.emergency => (
        color: tokens.error,
        icon: Icons.emergency_outlined,
        label: ArStrings.typeEmergency,
      ),
      AppStatusKind.expiring => (
        color: tokens.warning,
        icon: Icons.schedule_outlined,
        label: ArStrings.badgeExpiring30,
      ),
      AppStatusKind.expired => (
        color: tokens.error,
        icon: Icons.warning_amber_outlined,
        label: ArStrings.badgeExpired,
      ),
      AppStatusKind.success => (
        color: tokens.success,
        icon: Icons.check,
        label: ArStrings.successSaved,
      ),
      AppStatusKind.lowStock => (
        color: tokens.warning,
        icon: Icons.inventory_2_outlined,
        label: ArStrings.badgeLowStock,
      ),
    };
  }
}

import '../../../core/database/tables/app_enums.dart';

/// Field visits are allowed for equine patients only.
abstract final class VisitKindPolicy {
  static void validate({required VisitKind kind, required bool isEquine}) {
    if (kind == VisitKind.field && !isEquine) {
      throw StateError('الزيارات الميدانية مسموحة للخيول فقط');
    }
  }

  static bool allowsFieldVisit(bool isEquine) => isEquine;
}

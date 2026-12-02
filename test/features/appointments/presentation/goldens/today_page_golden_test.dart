import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template/core/database/app_database.dart';
import 'package:template/core/database/tables/app_enums.dart';
import 'package:template/core/theme/app_theme.dart';
import 'package:template/core/utils/request_status.dart';
import 'package:template/features/appointments/domain/usecases/cancel_appointment_usecase.dart';
import 'package:template/features/appointments/domain/usecases/get_appointment_usecase.dart';
import 'package:template/features/appointments/domain/usecases/list_appointments_usecase.dart';
import 'package:template/features/appointments/domain/usecases/mark_appointment_attended_usecase.dart';
import 'package:template/features/appointments/domain/usecases/save_appointment_usecase.dart';
import 'package:template/features/appointments/presentation/cubit/today_appointments_cubit.dart';
import 'package:template/features/appointments/presentation/pages/today_appointments_page.dart';
import 'package:template/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:template/features/inventory/domain/usecases/list_stock_overview_usecase.dart';
import 'package:template/features/owners/domain/usecases/get_owner_usecase.dart';
import 'package:template/features/patients/domain/usecases/get_patient_usecase.dart';
import 'package:template/features/settings/domain/usecases/get_setting_usecase.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../helpers/fake_reminder_scheduler.dart';
import '../../../../helpers/load_fonts.dart';

class _MockList extends Mock implements ListAppointmentsUseCase {}

class _MockCancel extends Mock implements CancelAppointmentUseCase {}

class _MockAttend extends Mock implements MarkAppointmentAttendedUseCase {}

class _MockGetAppointment extends Mock implements GetAppointmentUseCase {}

class _MockSave extends Mock implements SaveAppointmentUseCase {}

class _MockGetPatient extends Mock implements GetPatientUseCase {}

class _MockGetOwner extends Mock implements GetOwnerUseCase {}

class _MockGetSetting extends Mock implements GetSettingUseCase {}

class _MockStock extends Mock implements ListStockOverviewUseCase {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await loadCairoFonts();
    await initializeDateFormatting('ar');
  });

  TodayAppointmentsCubit buildCubit() => TodayAppointmentsCubit(
    listAppointments: _MockList(),
    cancelAppointment: _MockCancel(),
    markAttended: _MockAttend(),
    getAppointment: _MockGetAppointment(),
    saveAppointment: _MockSave(),
    getPatient: _MockGetPatient(),
    getOwner: _MockGetOwner(),
    getSetting: _MockGetSetting(),
    listStockOverview: _MockStock(),
    reminderScheduler: FakeReminderScheduler(),
    now: () => DateTime(2024, 6, 5, 9, 30),
  );

  DayAppointmentVm vm() {
    final start = DateTime(2024, 6, 5, 10, 0);
    final appt = Appointment(
      createdAt: start,
      updatedAt: start,
      id: 1,
      patientId: 1,
      ownerId: 1,
      startAt: start,
      endAt: start.add(const Duration(minutes: 30)),
      title: 'فحص',
      isCompleted: false,
      type: AppointmentType.checkup,
      status: AppointmentStatus.scheduled,
    );
    return DayAppointmentVm(
      appointment: appt,
      patientName: 'ميمي',
      ownerName: 'أحمد',
      speciesName: 'قط',
    );
  }

  Future<void> pumpToday(WidgetTester tester, {required ThemeData theme}) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final item = vm();
    final cubit = buildCubit();
    cubit.emit(
      TodayAppointmentsState(
        status: RequestStatus.success,
        selectedDay: DateTime(2024, 6, 5),
        doctorName: 'سارة',
        appointments: [item.appointment],
        dayItems: [item],
        nextUp: item,
        weekAppointmentDays: {DateTime(2024, 6, 5)},
        summary: const TodaySummary(total: 1, waiting: 1, done: 0, stockAlerts: 1),
        alerts: const [StockAlertVm(productId: 1, productName: 'مضاد حيوي', badge: StockBadge.low)],
      ),
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        builder: (context, child) {
          return MaterialApp(
            theme: theme,
            locale: const Locale('ar'),
            builder: (context, nested) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: nested ?? const SizedBox.shrink(),
              ),
            ),
            home: child,
          );
        },
        child: TodayAppointmentsPage(cubit: cubit),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('today page light golden', (tester) async {
    await pumpToday(tester, theme: AppTheme.lightTheme);
    await expectLater(find.byType(TodayAppointmentsPage), matchesGoldenFile('today_light.png'));
    await expectLater(
      find.byType(TodayAppointmentsPage),
      matchesGoldenFile('../../../../../docs/screens/today/today_light.png'),
    );
  });

  testWidgets('today page dark golden', (tester) async {
    await pumpToday(tester, theme: AppTheme.darkTheme);
    await expectLater(find.byType(TodayAppointmentsPage), matchesGoldenFile('today_dark.png'));
    await expectLater(
      find.byType(TodayAppointmentsPage),
      matchesGoldenFile('../../../../../docs/screens/today/today_dark.png'),
    );
  });
}

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/appointments/presentation/pages/appointment_form_page.dart';
import '../../features/debug/presentation/pages/theme_gallery_screen.dart';
import '../../features/appointments/presentation/pages/calendar_page.dart';
import '../../features/appointments/presentation/pages/today_appointments_page.dart';
import '../../features/inventory/presentation/pages/adjust_stock_page.dart';
import '../../features/inventory/presentation/pages/inventory_page.dart';
import '../../features/inventory/presentation/pages/product_form_page.dart';
import '../../features/inventory/presentation/pages/product_movements_page.dart';
import '../../features/inventory/presentation/pages/receive_stock_page.dart';
import '../../features/inventory/presentation/pages/suppliers_page.dart';
import '../../features/owners/presentation/pages/owner_detail_page.dart';
import '../../features/owners/presentation/pages/owner_form_page.dart';
import '../../features/owners/presentation/pages/owners_list_page.dart';
import '../../features/patients/presentation/pages/patient_detail_page.dart';
import '../../features/patients/presentation/pages/patient_form_page.dart';
import '../../features/pharmacy/presentation/pages/dispense_flow_page.dart';
import '../../features/pharmacy/presentation/pages/dose_calculator_page.dart';
import '../../features/pharmacy/presentation/pages/prescription_form_page.dart';
import '../../features/reminders/presentation/pages/reminders_health_page.dart';
import '../../features/settings/presentation/pages/appointment_durations_page.dart';
import '../../features/settings/presentation/pages/more_page.dart';
import '../../features/visits/presentation/pages/visit_detail_page.dart';
import '../../features/visits/presentation/pages/visit_form_page.dart';
import '../presentation/shell/app_shell.dart';

final _rootKey = GlobalKey<NavigatorState>();

GoRouter createAppRouter() {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/today',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/today', builder: (context, state) => const TodayAppointmentsPage()),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/owners', builder: (context, state) => const OwnersListPage())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/inventory', builder: (context, state) => const InventoryPage()),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/more', builder: (context, state) => const MorePage())],
          ),
        ],
      ),
      GoRoute(path: '/calendar', builder: (context, state) => const CalendarPage()),
      GoRoute(
        path: '/appointments/new',
        builder: (context, state) {
          final patientId = int.tryParse(state.uri.queryParameters['patientId'] ?? '');
          final ownerId = int.tryParse(state.uri.queryParameters['ownerId'] ?? '');
          final locationId = int.tryParse(state.uri.queryParameters['locationId'] ?? '');
          return AppointmentFormPage(
            patientId: patientId,
            ownerId: ownerId,
            locationId: locationId,
          );
        },
      ),
      GoRoute(
        path: '/appointments/:id/edit',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return AppointmentFormPage(appointmentId: id);
        },
      ),
      GoRoute(path: '/owners/new', builder: (context, state) => const OwnerFormPage()),
      GoRoute(
        path: '/owners/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return OwnerDetailPage(ownerId: id);
        },
      ),
      GoRoute(
        path: '/owners/:id/edit',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return OwnerFormPage(ownerId: id);
        },
      ),
      GoRoute(
        path: '/owners/:ownerId/patients/new',
        builder: (context, state) {
          final ownerId = int.parse(state.pathParameters['ownerId']!);
          return PatientFormPage(ownerId: ownerId);
        },
      ),
      GoRoute(
        path: '/owners/:ownerId/patients/:patientId/edit',
        builder: (context, state) {
          final ownerId = int.parse(state.pathParameters['ownerId']!);
          final patientId = int.parse(state.pathParameters['patientId']!);
          return PatientFormPage(ownerId: ownerId, patientId: patientId);
        },
      ),
      GoRoute(
        path: '/patients/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return PatientDetailPage(patientId: id);
        },
      ),
      GoRoute(
        path: '/patients/:patientId/visits/new',
        builder: (context, state) {
          final patientId = int.parse(state.pathParameters['patientId']!);
          final ownerId = int.tryParse(state.uri.queryParameters['ownerId'] ?? '') ?? 0;
          final equine = state.uri.queryParameters['equine'] == 'true';
          final appointmentId = int.tryParse(state.uri.queryParameters['appointmentId'] ?? '');
          return VisitFormPage(
            patientId: patientId,
            ownerId: ownerId,
            isEquine: equine,
            appointmentId: appointmentId,
          );
        },
      ),
      GoRoute(
        path: '/visits/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return VisitDetailPage(visitId: id);
        },
      ),
      GoRoute(
        path: '/visits/:id/edit',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          final patientId = int.tryParse(state.uri.queryParameters['patientId'] ?? '') ?? 0;
          final ownerId = int.tryParse(state.uri.queryParameters['ownerId'] ?? '') ?? 0;
          final equine = state.uri.queryParameters['equine'] == 'true';
          return VisitFormPage(
            visitId: id,
            patientId: patientId,
            ownerId: ownerId,
            isEquine: equine,
          );
        },
      ),
      GoRoute(
        path: '/inventory/products/new',
        builder: (context, state) => const ProductFormPage(),
      ),
      GoRoute(
        path: '/inventory/products/:id/edit',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return ProductFormPage(productId: id);
        },
      ),
      GoRoute(
        path: '/inventory/products/:id/receive',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return ReceiveStockPage(productId: id);
        },
      ),
      GoRoute(
        path: '/inventory/products/:id/adjust',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return AdjustStockPage(productId: id);
        },
      ),
      GoRoute(
        path: '/inventory/products/:id/movements',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return ProductMovementsPage(productId: id);
        },
      ),
      GoRoute(path: '/inventory/suppliers', builder: (context, state) => const SuppliersPage()),
      GoRoute(
        path: '/pharmacy/prescriptions/new',
        builder: (context, state) {
          final patientId = int.tryParse(state.uri.queryParameters['patientId'] ?? '') ?? 0;
          final visitId = int.tryParse(state.uri.queryParameters['visitId'] ?? '');
          return PrescriptionFormPage(patientId: patientId, visitId: visitId);
        },
      ),
      GoRoute(
        path: '/pharmacy/dispense',
        builder: (context, state) {
          final patientId = int.tryParse(state.uri.queryParameters['patientId'] ?? '') ?? 0;
          final ownerId = int.tryParse(state.uri.queryParameters['ownerId'] ?? '') ?? 0;
          final visitId = int.tryParse(state.uri.queryParameters['visitId'] ?? '');
          final invoiceId = int.tryParse(state.uri.queryParameters['invoiceId'] ?? '');
          return DispenseFlowPage(
            patientId: patientId,
            ownerId: ownerId,
            visitId: visitId,
            invoiceId: invoiceId,
          );
        },
      ),
      GoRoute(
        path: '/pharmacy/dose-calculator',
        builder: (context, state) => const DoseCalculatorPage(),
      ),
      GoRoute(
        path: '/settings/appointment-durations',
        builder: (context, state) => const AppointmentDurationsPage(),
      ),
      GoRoute(path: '/reminders/health', builder: (context, state) => const RemindersHealthPage()),
      if (kDebugMode)
        GoRoute(path: '/debug/theme', builder: (context, state) => const ThemeGalleryScreen()),
      // Back-compat redirect from old home
      GoRoute(path: '/', redirect: (context, state) => '/today'),
    ],
  );
}

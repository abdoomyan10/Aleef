import 'package:go_router/go_router.dart';

import '../../features/owners/presentation/pages/owner_detail_page.dart';
import '../../features/owners/presentation/pages/owner_form_page.dart';
import '../../features/owners/presentation/pages/owners_list_page.dart';
import '../../features/patients/presentation/pages/patient_detail_page.dart';
import '../../features/patients/presentation/pages/patient_form_page.dart';
import '../../features/reminders/presentation/pages/reminders_health_page.dart';

GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const OwnersListPage()),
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
      GoRoute(path: '/reminders/health', builder: (context, state) => const RemindersHealthPage()),
    ],
  );
}

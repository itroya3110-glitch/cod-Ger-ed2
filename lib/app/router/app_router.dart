import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/clinic_management/presentation/home_screen.dart';
import '../../features/consultation/presentation/consultation_wizard_screen.dart';
import '../../features/patients/presentation/clients_screen.dart';
import '../../features/patients/presentation/patient_detail_screen.dart';
import '../../features/reports_printing/presentation/report_preview_screen.dart';

/// Rutas principales de VetET.
abstract final class AppRoutes {
  static const login = '/login';
  static const home = '/home';
  static const clients = '/clients';
  static const patientDetail = '/patient';
  static const consultation = '/consultation';
  static const reportPreview = '/report-preview';
}

/// Router base de la aplicación.
GoRouter createAppRouter({String initialLocation = AppRoutes.login}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.clients,
        builder: (context, state) => const ClientsScreen(),
      ),
      GoRoute(
        path: AppRoutes.patientDetail,
        builder: (context, state) => const PatientDetailScreen(),
      ),
      GoRoute(
        path: AppRoutes.consultation,
        builder: (context, state) => const ConsultationWizardScreen(),
      ),
      GoRoute(
        path: AppRoutes.reportPreview,
        builder: (context, state) => const ReportPreviewScreen(),
      ),
    ],
  );
}

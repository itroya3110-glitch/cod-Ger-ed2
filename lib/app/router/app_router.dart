import 'package:go_router/go_router.dart';

import '../../features/agenda/presentation/agenda_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/clinic_management/presentation/help_screen.dart';
import '../../features/clinic_management/presentation/home_screen.dart';
import '../../features/clinic_management/presentation/settings_screen.dart';
import '../../features/clinic_management/presentation/supplies_balance_screen.dart';
import '../../features/consultation/presentation/consultation_wizard_screen.dart';
import '../../features/consultation/presentation/consultations_history_screen.dart';
import '../../features/consultation/presentation/gynecology_screen.dart';
import '../../features/consultation/presentation/odontogram_screen.dart';
import '../../features/onboarding_clinic/presentation/onboarding_tour_screen.dart';
import '../../features/patients/presentation/client_detail_screen.dart';
import '../../features/patients/presentation/clients_screen.dart';
import '../../features/patients/presentation/patient_detail_screen.dart';
import '../../features/reports_printing/presentation/report_preview_screen.dart';
import '../../features/saas_admin/presentation/saas_admin_screen.dart';

/// Rutas principales de VetET.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const tour = '/tour';
  static const login = '/login';
  static const home = '/home';
  static const clients = '/clients';
  static const clientDetail = '/client-detail';
  static const patientDetail = '/patient';
  static const consultation = '/consultation';
  static const reportPreview = '/report-preview';
  static const settings = '/settings';
  static const suppliesBalance = '/supplies-balance';
  static const odontogram = '/odontogram';
  static const gynecology = '/gynecology';
  static const agenda = '/agenda';
  static const help = '/help';
  static const consultationsHistory = '/consultations-history';
  static const saasAdmin = '/saas-admin';
}

/// Router base de la aplicación.
GoRouter createAppRouter({String initialLocation = AppRoutes.splash}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.tour,
        builder: (context, state) => const OnboardingTourScreen(),
      ),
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
        path: AppRoutes.clientDetail,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return ClientDetailScreen(client: extra ?? const {});
        },
      ),
      GoRoute(
        path: AppRoutes.patientDetail,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return PatientDetailScreen(patient: extra);
        },
      ),
      GoRoute(
        path: AppRoutes.consultation,
        builder: (context, state) => const ConsultationWizardScreen(),
      ),
      GoRoute(
        path: AppRoutes.reportPreview,
        builder: (context, state) => const ReportPreviewScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.suppliesBalance,
        builder: (context, state) => const SuppliesBalanceScreen(),
      ),
      GoRoute(
        path: AppRoutes.odontogram,
        builder: (context, state) => const OdontogramScreen(),
      ),
      GoRoute(
        path: AppRoutes.gynecology,
        builder: (context, state) => const GynecologyScreen(),
      ),
      GoRoute(
        path: AppRoutes.agenda,
        builder: (context, state) => const AgendaScreen(),
      ),
      GoRoute(
        path: AppRoutes.help,
        builder: (context, state) => const HelpScreen(),
      ),
      GoRoute(
        path: AppRoutes.consultationsHistory,
        builder: (context, state) => const ConsultationsHistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.saasAdmin,
        builder: (context, state) => const SaasAdminScreen(),
      ),
    ],
  );
}

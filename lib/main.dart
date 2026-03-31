import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/providers/session_provider.dart';
import 'core/providers/alert_provider.dart';
import 'core/providers/task_provider.dart';
import 'core/services/location_service.dart';
import 'core/services/sensor_service.dart';
import 'core/services/ml_service.dart';
import 'features/auth/screens/splash_screen.dart';

import 'features/auth/screens/role_selection_screen.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/register_screen.dart';
import 'features/patient/screens/patient_home_screen.dart';
import 'features/patient/screens/reminder_screen.dart';
import 'features/patient/screens/task_guidance_screen.dart';
import 'features/patient/screens/face_recognition_screen.dart';
import 'features/patient/screens/emergency_screen.dart';
import 'features/caregiver/screens/caregiver_main_screen.dart';
import 'features/caregiver/screens/people_list_screen.dart';
import 'features/caregiver/screens/questionnaire_screen.dart';
import 'features/caregiver/screens/pairing_screen.dart';
import 'features/patient/screens/scan_person_screen.dart';
import 'core/services/api_client.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ApiClient.init();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const MemoraApp());
}

class MemoraApp extends StatelessWidget {
  const MemoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SessionProvider()),
        ChangeNotifierProvider(create: (_) => AlertProvider()),
        ChangeNotifierProvider(create: (_) => SensorService()),
        ChangeNotifierProvider(create: (_) => LocationService()),
        Provider(create: (_) => MLService()),

        ChangeNotifierProxyProvider<SessionProvider, TaskProvider>(
          create: (ctx) => TaskProvider(
            ctx.read<SessionProvider>(),
          ),
          update: (_, sessionP, prev) =>
              prev ?? TaskProvider(sessionP),
        ),
      ],

      child: MaterialApp(
        title: 'Memora',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: '/splash',
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/splash':
              return _fadeRoute(const SplashScreen());
            case '/role-selection':
              return _slideRoute(const RoleSelectionScreen());
            case '/login':
              final role = settings.arguments as String? ?? 'patient';
              return _slideRoute(LoginScreen(role: role));
            case '/register':
              return _slideRoute(const RegisterScreen());
            case '/patient-home':
              return _fadeRoute(const PatientHomeScreen());
            case '/reminder':
              return _slideRoute(const ReminderScreen());
            case '/task-guidance':
              return _slideRoute(const TaskGuidanceScreen());
            case '/face-recognition':
              return _slideRoute(const FaceRecognitionScreen());
            case '/emergency':
              return PageRouteBuilder(
                pageBuilder: (_, __, ___) => const EmergencyScreen(),
                transitionsBuilder: (_, anim, __, child) => FadeTransition(
                  opacity: anim,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.95, end: 1.0).animate(anim),
                    child: child,
                  ),
                ),
                transitionDuration: const Duration(milliseconds: 300),
              );
            case '/caregiver-home':
              return _fadeRoute(const CaregiverMainScreen());
            case '/scan-person':
              return _slideRoute(const ScanPersonScreen());
            case '/people-list':
              return _slideRoute(const PeopleListScreen());
            case '/questionnaire':
              return _slideRoute(const QuestionnaireScreen());
            case '/pairing':
              return _slideRoute(const PairingScreen());
            default:
              return _fadeRoute(const SplashScreen());
          }
        },
      ),
    );
  }

  static PageRoute _fadeRoute(Widget page) => PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 350),
      );

  static PageRoute _slideRoute(Widget page) => PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, anim, __, child) {
          final offset = Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic));
          return SlideTransition(position: offset, child: child);
        },
        transitionDuration: const Duration(milliseconds: 320),
      );
}

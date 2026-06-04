import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/mobile_landing_swipe_screen.dart';
import 'screens/mobile_landing_unfold_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/role_selection_screen.dart';
import 'screens/onboarding_worker_start_screen.dart';
import 'screens/onboarding_worker_cv_screen.dart';
import 'screens/onboarding_worker_step1_screen.dart';
import 'screens/onboarding_worker_step2_screen.dart';
import 'screens/onboarding_worker_step3_screen.dart';
import 'screens/onboarding_employer_step1_screen.dart';
import 'screens/onboarding_employer_step2_screen.dart';
import 'screens/dev_screen_picker.dart';

void main() {
  runApp(const WorkNowApp());
}

class WorkNowApp extends StatelessWidget {
  const WorkNowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WorkNow',
      debugShowCheckedModeBanner: false,
      theme: appTheme(),
      initialRoute: '/dev',
      routes: {
        '/dev': (_) => const DevScreenPicker(),
        '/splash': (_) => const SplashScreen(),
        '/landing-swipe': (_) => const MobileLandingSwipeScreen(),
        '/landing-unfold': (_) => const MobileLandingUnfoldScreen(),
        '/login': (_) => const LoginScreen(),
        '/signup': (_) => const SignUpScreen(),
        '/role-selection': (_) => const RoleSelectionScreen(),
        '/onboarding/start': (_) => const OnboardingWorkerStartScreen(),
        '/onboarding/cv': (_) => const OnboardingWorkerCVScreen(),
        '/onboarding/step1': (_) => const OnboardingWorkerStep1Screen(),
        '/onboarding/step2': (_) => const OnboardingWorkerStep2Screen(),
        '/onboarding/step3': (_) => const OnboardingWorkerStep3Screen(),
        '/onboarding/employer/step1': (_) => const OnboardingEmployerStep1Screen(),
        '/onboarding/employer/step2': (_) => const OnboardingEmployerStep2Screen(),
      },
    );
  }
}

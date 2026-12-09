import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'presentation/pages/onboarding/splash_onboarding_page.dart';
import 'presentation/provider/controller/auth_controller.dart';
import 'presentation/provider/controller/report_controller.dart';
import 'presentation/provider/controller/adoption_controller.dart';
import 'presentation/provider/controller/notification_controller.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => NotificationController()),
        ChangeNotifierProvider(create: (_) => ReportController()),
        ChangeNotifierProvider(create: (_) => AdoptionController()),
      ],
      child: const RescuePawApp(),
    ),
  );
}

class RescuePawApp extends StatelessWidget {
  const RescuePawApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RescuePaw',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashOnboardingPage(),
    );
  }
}
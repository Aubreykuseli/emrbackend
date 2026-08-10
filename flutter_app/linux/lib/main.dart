import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/config/routes.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/presentation/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Platform-specific initialization
  if (!kIsWeb) {
    if (Platform.isAndroid) {
      // Android-specific setup
    } else if (Platform.isIOS) {
      // iOS-specific setup
    }
  }

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations(
    [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ],
  );

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      debugShowCheckedModeBanner: false,
      routes: AppRoutes.routes,
      // On Flutter Web, the default Navigator resolves its initial route from
      // the browser's current URL — so a hot restart (or a plain page
      // refresh) while sitting on e.g. "/patients" would reopen that screen
      // directly, skipping the splash/auth check entirely. Overriding
      // onGenerateInitialRoutes forces every fresh app launch to start at
      // SplashScreen, which then re-validates the session and routes to
      // Login or Home accordingly.
      onGenerateInitialRoutes: (initialRoute) {
        return [
          MaterialPageRoute(builder: (context) => const SplashScreen()),
        ];
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/config/routes.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/core/utils/extensions.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);
  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);
    _fadeIn = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _controller.forward();
    // Navigate immediately based on token presence (don't call checkAuthStatus with potentially expired tokens)
    WidgetsBinding.instance.addPostFrameCallback((_) => _initializeApp());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _initializeApp() async {
    // Wait for splash animation to show
    await Future.delayed(const Duration(milliseconds: 1200));

    // Widget can be disposed mid-await (e.g. a hot reload/restart tears
    // down this screen while we're still waiting). Using `context` or
    // `ref` after that throws "deactivated widget" errors that were
    // silently aborting navigation and leaving the splash spinning
    // forever. Re-check `mounted` after every await, not just once up
    // front.
    if (!mounted) return;

    // Check authentication status and navigate accordingly.
    // This avoids always sending users to Home during refresh.
    try {
      // Hard cap so a hung/very slow network call (dev backend down,
      // CORS misconfig, etc.) can never leave the user staring at the
      // splash screen indefinitely — ApiClient already times out at
      // AppConfig.apiTimeout (30s), this is just a belt-and-braces upper
      // bound in case that ever doesn't fire.
      await ref.read(authProvider.notifier).checkAuthStatus().timeout(
        const Duration(seconds: 20),
        onTimeout: () {
          if (kDebugMode) print('[SPLASH] Auth check timed out — treating as logged out');
        },
      );

      if (!mounted) return;

      final authState = ref.read(authProvider);
      if (authState.isAuthenticated) {
        if (kDebugMode) print('[SPLASH] Authenticated — going to home (Admissions)');
        AppRoutes.goToHomeWithInitialNav(context, 'admissions');
      } else {
        if (kDebugMode) print('[SPLASH] Not authenticated — going to login');
        AppRoutes.goToLogin(context);
      }
    } catch (e) {
      // On unexpected errors, fall back to login so users can re-authenticate.
      if (kDebugMode) print('[SPLASH] Auth check failed: $e — going to login');
      if (!mounted) return;
      AppRoutes.goToLogin(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: context.pagePadding,
            child: FadeTransition(
              opacity: _fadeIn,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // FittedBox keeps the two logos + divider from ever
                  // overflowing horizontally on very narrow (<320dp) phones.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset('assets/images/must.png', height: 60),
                        Container(
                          width: 1,
                          height: 48,
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          color: AppTheme.border,
                        ),
                        Image.asset('assets/images/global.png', height: 50),
                      ],
                    ),
                  ),
                  SizedBox(height: context.sp(32)),
                  Text(
                    AppConfig.appName,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  SizedBox(height: context.sp(6)),
                  Text(
                    AppConfig.hospitalName,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  SizedBox(height: context.sp(40)),
                  const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

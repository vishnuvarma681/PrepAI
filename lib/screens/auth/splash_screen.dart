import 'package:flutter/material.dart';

import '../../config/routes.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_logo.dart';

/// Shows the logo while Firebase restores a saved session, then routes to
/// the dashboard (signed in) or the login screen.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    // Subscribe first so the first auth event is not missed.
    final userFuture = AuthService.instance.authStateChanges.first.timeout(
      const Duration(seconds: 8),
      onTimeout: () => AuthService.instance.currentUser,
    );
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    final user = await userFuture;
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(
      user == null ? AppRoutes.login : AppRoutes.home,
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppLogo(size: 104),
            SizedBox(height: 32),
            SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
          ],
        ),
      ),
    );
  }
}

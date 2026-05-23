import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../repo/auth_repo.dart';
import '../routes/app_routes.dart';
import '../utils/injection.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    var loggedIn = false;
    try {
      loggedIn = await getIt<AuthRepo>().isLoggedIn();
    } catch (_) {
      // Secure storage can fail on some devices — show login.
      loggedIn = false;
    }

    if (!mounted) return;

    Navigator.pushReplacementNamed(
      context,
      loggedIn ? AppRoutes.conversations : AppRoutes.login,
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: CircularProgressIndicator(color: AppColors.primaryDark),
      ),
    );
  }
}

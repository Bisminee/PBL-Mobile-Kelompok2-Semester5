import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_assets.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../services/auth_listenable.dart';
import '../../services/onboarding_state.dart';
import '../../widgets/splash/orbit_rings.dart';

/// Layar pembuka: logo Sera-Z, lalu menuju Home bila masih login, atau ke
/// onboarding (hanya sekali) dan Login bila belum.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Status onboarding dibaca bersamaan dengan animasi splash, jadi tidak
    // menambah waktu tunggu.
    final onboardingDone = loadOnboardingDone();
    _timer = Timer(const Duration(seconds: 2), () async {
      final done = await onboardingDone;
      if (!mounted) return;
      context.go(
        splashDestination(
          signedIn: authListenable.isSignedIn,
          onboardingDone: done,
        ),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: OrbitRings()),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    AppAssets.logo,
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Sera-Z',
                  style: AppTextStyles.display.copyWith(fontSize: 40),
                ),
                const SizedBox(height: 10),
                Text(
                  'FASHION INTELLIGENCE',
                  style: AppTextStyles.mono(10, ls: 3),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 120,
            left: 0,
            right: 0,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 24, height: 2, color: AppColors.textPrimary),
                  Container(width: 24, height: 2, color: AppColors.border),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:sera_z/config/app_routes.dart';
import 'package:sera_z/services/onboarding_state.dart';

void main() {
  group('splashDestination', () {
    test('pengguna yang masih login langsung ke Home', () {
      expect(
        splashDestination(signedIn: true, onboardingDone: false),
        AppRoutes.home,
      );
      expect(
        splashDestination(signedIn: true, onboardingDone: true),
        AppRoutes.home,
      );
    });

    test('belum login dan belum pernah onboarding ke onboarding', () {
      expect(
        splashDestination(signedIn: false, onboardingDone: false),
        AppRoutes.onboarding,
      );
    });

    test('belum login tetapi sudah pernah onboarding ke Login', () {
      expect(
        splashDestination(signedIn: false, onboardingDone: true),
        AppRoutes.login,
      );
    });
  });
}

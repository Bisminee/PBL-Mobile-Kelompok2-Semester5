import 'package:flutter/foundation.dart' show debugPrint;

import '../config/app_routes.dart';
import 'local_db.dart';
import 'profile_prefs.dart';

/// Penanda onboarding disimpan per perangkat, bukan per akun, karena
/// onboarding tampil sebelum pengguna login.
const String onboardingOwnerUid = '__device__';
const String onboardingDoneKey = 'onboarding_done';

/// Menentukan tujuan setelah splash.
///
/// Pengguna yang masih login langsung ke Home. Pengguna yang belum login
/// hanya melihat onboarding sekali; berikutnya langsung ke Login.
String splashDestination({
  required bool signedIn,
  required bool onboardingDone,
}) {
  if (signedIn) return AppRoutes.home;
  return onboardingDone ? AppRoutes.login : AppRoutes.onboarding;
}

/// Membaca apakah onboarding pernah diselesaikan atau dilewati.
/// Bila database gagal dibaca, onboarding dianggap belum selesai.
Future<bool> loadOnboardingDone({LocalDb? db}) async {
  try {
    final raw = await (db ?? LocalDb.instance).preference(
      onboardingDoneKey,
      ownerUid: onboardingOwnerUid,
    );
    return parseBoolPreference(raw, fallback: false);
  } catch (error) {
    debugPrint('Status onboarding tidak terbaca: $error');
    return false;
  }
}

/// Menandai onboarding selesai. Kegagalan menyimpan tidak menghalangi
/// pengguna lanjut ke Login.
Future<void> markOnboardingDone({LocalDb? db}) async {
  try {
    await (db ?? LocalDb.instance).setPreference(
      onboardingDoneKey,
      encodeBoolPreference(true),
      ownerUid: onboardingOwnerUid,
    );
  } catch (error) {
    debugPrint('Status onboarding gagal disimpan: $error');
  }
}

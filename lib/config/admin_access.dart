import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

/// Pembatasan akses halaman Admin Master Data (F-04).
/// Pengguna biasa ditolak meskipun mengakses path rute secara langsung.
class AdminAccess {
  AdminAccess._();

  /// Allowlist UID admin yang disepakati tim.
  static const Set<String> allowlistedUids = <String>{
    // Tambahkan UID Firebase akun admin tim di sini bila diperlukan
  };

  static bool _firestoreIsAdmin = false;

  @visibleForTesting
  static bool? debugOverride;

  /// Diperbarui saat profil pengguna dimuat dari Firestore (profiles/{uid}.isAdmin).
  static void setFirestoreAdmin(bool isAdmin) {
    _firestoreIsAdmin = isAdmin;
  }

  static void reset() {
    _firestoreIsAdmin = false;
  }

  static bool canAccessUid(String? uid) {
    if (debugOverride != null) return debugOverride!;
    if (uid == null || uid.isEmpty) return false;
    if (_firestoreIsAdmin) return true;
    return allowlistedUids.contains(uid);
  }

  static bool canAccessCurrentUser() {
    if (debugOverride != null) return debugOverride!;
    try {
      return canAccessUid(FirebaseAuth.instance.currentUser?.uid);
    } catch (_) {
      return false;
    }
  }
}
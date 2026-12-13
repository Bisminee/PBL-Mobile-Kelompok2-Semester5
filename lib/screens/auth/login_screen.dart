import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_assets.dart';
import '../../config/app_colors.dart';
import '../../config/app_routes.dart';
import '../../config/app_text_styles.dart';
import '../../services/auth_listenable.dart';
import '../../services/auth_service.dart';
import '../../services/network_check.dart';
import '../../services/providers.dart';
import '../../services/user_repository.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/responsive.dart';

/// Hanya aktif pada build uji tanpa Firebase
/// (`flutter build apk --dart-define=DEV_SKIP_AUTH=true`).
const bool _devSkipAuth = bool.fromEnvironment('DEV_SKIP_AUTH');

/// Pesan yang tampil bila login dicoba tanpa koneksi internet.
const String pesanTanpaInternet = 'Tidak ada koneksi internet.';

/// Halaman masuk dengan Google.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.connectionCheck});

  /// Pemeriksa koneksi internet. Null berarti [hasInternetConnection];
  /// diganti di test.
  final Future<bool> Function()? connectionCheck;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final AuthService _authService = AuthService();
  final UserRepository _userRepository = UserRepository();
  bool _loading = false;
  String? _error;

  /// Mode uji aktif bila flag build dipasang, atau bila Firebase gagal dimuat
  /// (mis. google-services.json belum ada). Jadi `flutter run` biasa pun tetap
  /// bisa dipakai untuk mencoba aplikasi.
  bool get _modeUji => kDebugMode || _devSkipAuth;

  @override
  void initState() {
    super.initState();
    if (_modeUji) {
      debugPrint(
        'Mode uji tanpa Firebase aktif: tombol "Masuk tanpa akun" tersedia.',
      );
    }
  }

  Future<bool> _online() => (widget.connectionCheck ?? hasInternetConnection)();

  Future<void> _signInWithGoogle() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // Tanpa internet, Google Sign-In hanya kembali seperti dibatalkan,
      // jadi koneksi diperiksa dulu agar pengguna mendapat pesan.
      if (!await _online()) {
        if (!mounted) return;
        setState(() => _error = pesanTanpaInternet);
        return;
      }
      final credential = await _authService.signInWithGoogle();
      final user = credential.user;
      if (user != null) {
        try {
          await _userRepository.ensureProfile(user);
        } catch (error) {
          // Login tetap dilanjutkan walau penulisan profil gagal, misalnya
          // karena aturan Firestore belum diatur.
          debugPrint('Gagal menyimpan profil pengguna: $error');
        }
        ref
            .read(authProvider.notifier)
            .setUser(
              AppUser(
                uid: user.uid,
                name:
                    user.displayName ??
                    user.email?.split('@').first ??
                    'Pengguna',
                email: user.email ?? '',
                photoUrl: user.photoURL,
              ),
            );
      }
      if (!mounted) return;
      context.go(AppRoutes.home);
    } on AuthCancelledException {
      // Koneksi bisa putus saat dialog Google terbuka; kegagalan itu juga
      // dilaporkan sebagai pembatalan.
      final online = await _online();
      if (!mounted) return;
      setState(() => _error = online ? null : pesanTanpaInternet);
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() => _error = _pesanError(error));
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _error = _modeUji
            ? 'Firebase belum dikonfigurasi di build ini. Pakai tombol '
                  '"Masuk tanpa akun" di atas.'
            : 'Gagal masuk. Periksa koneksi lalu coba lagi.',
      );
      debugPrint('Login gagal: $error');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Masuk sebagai tamu untuk build uji tanpa Firebase.
  /// Tidak menulis apa pun ke cloud; hanya membuka kunci rute aplikasi.
  Future<void> _continueWithoutLogin() async {
    var name = 'Mode Uji';
    try {
      name =
          await ref
              .read(localDbProvider)
              .preference('display_name', ownerUid: 'mode-uji') ??
          name;
    } catch (_) {
      // Database belum siap: pakai nama bawaan.
    }
    authListenable.debugSignIn();
    ref
        .read(authProvider.notifier)
        .setUser(AppUser(uid: 'mode-uji', name: name, email: 'tanpa-akun'));
    // Pindah eksplisit; jangan hanya bergantung pada redirect router.
    if (mounted) context.go(AppRoutes.home);
  }

  String _pesanError(FirebaseAuthException error) {
    switch (error.code) {
      case 'network-request-failed':
        return pesanTanpaInternet;
      case 'missing-id-token':
        return 'Konfigurasi Firebase belum benar. Periksa SHA-1 aplikasi.';
      case 'account-exists-with-different-credential':
        return 'Email ini sudah terdaftar dengan metode login lain.';
      default:
        return 'Gagal masuk: ${error.message ?? error.code}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ContentWidth(
            maxWidth: 440,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(AppAssets.logo, width: 40, height: 40),
                    ),
                    const SizedBox(width: 10),
                    Text('Sera-Z', style: AppTextStyles.h3),
                  ],
                ),
                const SizedBox(height: 40),
                Text('Selamat datang\nkembali', style: AppTextStyles.display),
                const SizedBox(height: 10),
                Text(
                  'Masuk untuk melanjutkan ke lemarimu.',
                  style: AppTextStyles.bodySecondary,
                ),
                if (_modeUji) ...[
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.secondaryBg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.accent),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'MODE UJI TANPA FIREBASE',
                          style: AppTextStyles.mono(10),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Login Google tidak aktif di build ini. Masuk tanpa akun '
                          'untuk mencoba kamera, lemari, dan rekomendasi.',
                          style: AppTextStyles.label.copyWith(fontSize: 12),
                        ),
                        const SizedBox(height: 12),
                        AppButton(
                          label: 'Masuk tanpa akun',
                          onPressed: _continueWithoutLogin,
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 36),
                Text(
                  'Masuk memakai akun Google. Login email dan password belum tersedia.',
                  style: AppTextStyles.bodySecondary,
                ),
                const SizedBox(height: 20),
                AppButton(
                  label: _loading ? 'Memproses...' : 'Masuk dengan Google',
                  onPressed: _loading ? null : _signInWithGoogle,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.accent,
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  'Sementara hanya login Google yang aktif.',
                  style: AppTextStyles.label.copyWith(fontSize: 11),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Expanded(child: Divider(color: AppColors.border)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text('atau', style: AppTextStyles.label),
                    ),
                    const Expanded(child: Divider(color: AppColors.border)),
                  ],
                ),
                const SizedBox(height: 20),
                AppButton(
                  label: 'Buat Akun Baru',
                  style: AppButtonStyle.outlined,
                  onPressed: () => context.push(AppRoutes.signup),
                ),
                const SizedBox(height: 32),
                Center(
                  child: Text.rich(
                    TextSpan(
                      style: AppTextStyles.label.copyWith(fontSize: 11),
                      children: [
                        const TextSpan(text: 'Dengan masuk, kamu menyetujui '),
                        TextSpan(
                          text: 'Syarat & Ketentuan',
                          style: AppTextStyles.labelBold.copyWith(fontSize: 11),
                        ),
                        const TextSpan(text: '\ndan '),
                        TextSpan(
                          text: 'Kebijakan Privasi',
                          style: AppTextStyles.labelBold.copyWith(fontSize: 11),
                        ),
                        const TextSpan(text: '.'),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

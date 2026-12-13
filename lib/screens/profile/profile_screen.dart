import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../config/app_routes.dart';
import '../../config/app_text_styles.dart';
import '../../services/auth_listenable.dart';
import '../../services/auth_service.dart';
import '../../services/photo_storage.dart';
import '../../services/profile_prefs.dart';
import '../../services/providers.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/circle_icon_button.dart';
import '../../widgets/common/responsive.dart';
import '../../widgets/profile/profile_menu_group.dart';

/// Profil dan pengaturan akun, termasuk logout.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final AuthService _authService = AuthService();
  bool _notif = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _muatPreferensi();
  }

  /// Preferensi disimpan di SQLite lokal (tabel app_preference), bukan di cloud,
  /// supaya tetap ada walau pengguna sedang offline.
  Future<void> _muatPreferensi() async {
    final uid = ref.read(activeUidProvider);
    if (uid == null) return;
    try {
      final nilai = await ref
          .read(localDbProvider)
          .preference('notif_enabled', ownerUid: uid);
      if (mounted) {
        setState(() => _notif = parseBoolPreference(nilai));
      }
    } catch (_) {
      // Database belum siap: pakai nilai bawaan.
    }
  }

  Future<void> _ubahNotif(bool value) async {
    final uid = ref.read(activeUidProvider);
    if (uid == null) return;
    setState(() => _notif = value);
    try {
      await ref
          .read(localDbProvider)
          .setPreference(
            'notif_enabled',
            encodeBoolPreference(value),
            ownerUid: uid,
          );
    } catch (error) {
      debugPrint('Gagal menyimpan preferensi notifikasi: $error');
    }
  }

  /// Dialog ubah nama tampilan. Menulis ke Firebase Auth dan `profiles/{uid}`.
  Future<void> _editName(AppUser? user) async {
    // Controller dibuang oleh dialog sendiri setelah animasi tutup selesai,
    // supaya tidak muncul layar merah "_dependents.isEmpty".
    final nama = await showDialog<String>(
      context: context,
      builder: (_) => _EditNameDialog(initialName: user?.name ?? ''),
    );

    if (nama == null || nama.isEmpty || nama == user?.name) return;
    final rapi = normalizeDisplayName(nama);
    if (rapi == null || rapi == user?.name) return;

    // Mode uji tidak punya sesi Firebase. Simpan nama lokal agar tidak
    // memanggil FirebaseAuth.instance dan memicu error/core-no-app.
    if (user?.uid == 'mode-uji') {
      setState(() => _busy = true);
      try {
        await ref
            .read(localDbProvider)
            .setPreference('display_name', rapi, ownerUid: user!.uid!);
        ref
            .read(authProvider.notifier)
            .setUser(
              AppUser(
                uid: user.uid,
                name: rapi,
                email: user.email,
                photoUrl: user.photoUrl,
              ),
            );
        _showMessage('Nama berhasil diubah.');
      } catch (error) {
        _showMessage('Gagal mengubah nama. Coba lagi.');
        debugPrint('Edit nama mode uji gagal: $error');
      } finally {
        if (mounted) setState(() => _busy = false);
      }
      return;
    }

    setState(() => _busy = true);
    try {
      final terbaru = await _authService.updateDisplayName(rapi);
      ref
          .read(authProvider.notifier)
          .setUser(
            AppUser(
              uid: terbaru.uid,
              name: terbaru.displayName ?? rapi,
              email: terbaru.email ?? user?.email ?? '',
              photoUrl: terbaru.photoURL,
            ),
          );
      _showMessage('Nama berhasil diubah.');
    } on AuthNotSignedInException {
      _showMessage('Login dulu untuk mengubah profil.');
    } catch (error) {
      _showMessage('Gagal mengubah nama. Coba lagi.');
      debugPrint('Edit nama gagal: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signOut() async {
    setState(() => _busy = true);
    try {
      await _authService.signOut();
      authListenable.setSignedIn(false);
      ref.read(authProvider.notifier).signOut();
      ref.read(scanSessionProvider.notifier).reset();
      ref.read(wardrobeProvider.notifier).clear();
      if (mounted) context.go(AppRoutes.login);
    } catch (error) {
      _showMessage('Gagal keluar. Coba lagi.');
      debugPrint('Logout gagal: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus akun?'),
        content: const Text(
          'Profil, lemari, dan riwayat akan dihapus permanen. '
          'Tindakan ini tidak bisa dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              'Hapus',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    final uid = ref.read(activeUidProvider);
    setState(() => _busy = true);

    try {
      await _authService.deleteAccount();
      if (uid != null) {
        await ref.read(localDbProvider).deleteUserData(uid);
        await PhotoStorage.deleteUserFolder(uid);
      }
      authListenable.setSignedIn(false);
      ref.read(authProvider.notifier).signOut();
      ref.read(scanSessionProvider.notifier).reset();
      ref.read(wardrobeProvider.notifier).clear();
      if (mounted) context.go(AppRoutes.login);
    } on AuthReauthRequiredException {
      _showMessage(
        'Sesi sudah lama. Silakan login ulang, lalu hapus akun dari halaman ini.',
      );
    } catch (error) {
      _showMessage('Gagal menghapus akun. Coba lagi.');
      debugPrint('Hapus akun gagal: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _avatar(AppUser? user) {
    final photoUrl = user?.photoUrl;
    if (photoUrl != null && photoUrl.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          photoUrl,
          width: 90,
          height: 90,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              Text(user?.initials ?? '?', style: AppTextStyles.h1),
        ),
      );
    }
    return Text(user?.initials ?? '?', style: AppTextStyles.h1);
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showInfo(String title, String body) => showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: Text(body, style: AppTextStyles.bodySecondary),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Tutup'),
        ),
      ],
    ),
  );

  Future<void> _showAppearance() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.light_mode_outlined),
            title: const Text('Terang'),
            subtitle: const Text('Tema aktif'),
            trailing: const Icon(Icons.check),
            onTap: () => Navigator.of(ctx).pop(),
          ),
          const ListTile(
            leading: Icon(Icons.dark_mode_outlined),
            title: Text('Gelap'),
            subtitle: Text('Belum tersedia di versi ini'),
            enabled: false,
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final outfitState = ref.watch(savedOutfitsProvider);
    final jumlahOutfit = outfitState.isLoading
        ? 0
        : (outfitState.valueOrNull?.length ?? 0);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ContentWidth(
            maxWidth: 560,
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: CircleIconButton(
                      icon: Icons.chevron_left,
                      onPressed: () => context.pop(),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        color: AppColors.secondaryBg,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border),
                      ),
                      alignment: Alignment.center,
                      child: _avatar(user),
                    ),
                    Container(
                      width: 26,
                      height: 26,
                      decoration: const BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.photo_camera_outlined,
                        color: Colors.white,
                        size: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(user?.name ?? 'Pengguna', style: AppTextStyles.h2),
                const SizedBox(height: 4),
                Text(
                  user?.email ?? 'Belum login',
                  style: AppTextStyles.bodySecondary,
                ),
                const SizedBox(height: 28),
                ProfileSectionLabel('ACCOUNT'),
                ProfileMenuGroup(
                  items: [
                    ProfileMenuItem(
                      icon: Icons.person_outline,
                      title: 'Edit Profile',
                      onTap: _busy ? null : () => _editName(user),
                    ),
                    ProfileMenuItem(
                      icon: Icons.bookmark_border,
                      title: 'Outfit Tersimpan',
                      value: '$jumlahOutfit',
                      onTap: () => context.push(AppRoutes.savedOutfits),
                    ),
                    ProfileMenuItem(
                      icon: Icons.lock_outline,
                      title: 'Change Password',
                      onTap: () => _showMessage(
                        'Akun ini memakai login Google, jadi kata sandi diatur di akun Google.',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const ProfileSectionLabel('PREFERENCES'),
                ProfileMenuGroup(
                  items: [
                    ProfileMenuItem(
                      icon: Icons.notifications_none,
                      title: 'Notifications',
                      trailing: Switch(
                        value: _notif,
                        activeThumbColor: Colors.white,
                        activeTrackColor: AppColors.accent,
                        onChanged: _ubahNotif,
                      ),
                    ),
                    ProfileMenuItem(
                      icon: Icons.contrast,
                      title: 'Appearance',
                      value: 'Terang',
                      onTap: _showAppearance,
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const ProfileSectionLabel('ABOUT'),
                ProfileMenuGroup(
                  items: [
                    ProfileMenuItem(
                      icon: Icons.info_outline,
                      title: 'About Sera-Z',
                      value: 'v1.0',
                      onTap: () => _showInfo(
                        'About Sera-Z',
                        'Sera-Z membantu memilih outfit dari pakaian yang '
                            'sudah kamu miliki. Klasifikasi jenis pakaian dan '
                            'ekstraksi warna berjalan di perangkat.',
                      ),
                    ),
                    ProfileMenuItem(
                      icon: Icons.shield_outlined,
                      title: 'Privacy Policy',
                      onTap: () => _showInfo(
                        'Privacy Policy',
                        'Foto dan data lemari disimpan di perangkat. Data akun '
                            'dipakai hanya untuk memisahkan lemari antar pengguna. '
                            'Tidak ada foto yang dikirim ke server untuk pelatihan '
                            'model.',
                      ),
                    ),
                    ProfileMenuItem(
                      icon: Icons.description_outlined,
                      title: 'Terms & Conditions',
                      onTap: () => _showInfo(
                        'Terms & Conditions',
                        'Sera-Z adalah prototipe tugas akademik. Hasil '
                            'klasifikasi dan rekomendasi dapat keliru dan tetap '
                            'perlu diperiksa pengguna sebelum dipakai.',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                AppButton(
                  label: _busy ? 'Memproses...' : 'Logout',
                  icon: Icons.logout,
                  style: AppButtonStyle.outlined,
                  height: 52,
                  onPressed: _busy ? null : _signOut,
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: _busy ? null : _deleteAccount,
                  icon: Icon(
                    Icons.delete_outline,
                    size: 18,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  label: Text(
                    'Hapus Akun',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('SERA-Z · VERSI 1.0.0', style: AppTextStyles.mono(10)),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Dialog ubah nama tampilan. Mengembalikan nama baru, atau null bila batal.
class _EditNameDialog extends StatefulWidget {
  const _EditNameDialog({required this.initialName});

  final String initialName;

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialName,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Profil'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Nama tampilan'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

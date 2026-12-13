import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../config/app_routes.dart';
import '../../config/app_text_styles.dart';
import '../../models/garment.dart';
import '../../models/garment_labels.dart';
import '../../models/scan_source.dart';
import '../../services/home_summary.dart';
import '../../services/network_check.dart';
import '../../services/providers.dart';
import '../../services/recommender.dart';
import '../../widgets/common/garment_photo.dart';
import '../../widgets/common/responsive.dart';
import '../../widgets/common/section_header.dart';
import '../../widgets/home/home_hero_banner.dart';
import '../../widgets/home/recommendation_card.dart';
import '../scan/gallery_pick.dart';

/// Membuka galeri, menyiapkan foto, lalu masuk ke pratinjau.
Future<void> _openGallery(BuildContext context, WidgetRef ref) async {
  final path = await pickGalleryPhoto(context, ref);
  if (path == null || !context.mounted) return;
  context.push(
    AppRoutes.cameraPreview,
    extra: PreviewArgs(path, ScanSource.gallery),
  );
}

/// Tab Home: sapaan, banner foto pakaian, ringkasan lemari, dan rekomendasi.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static const _offlinePreferenceMessage =
      'Perlu Tersambung Internet Untuk Menyimpan Preferensi';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncPreferences());
  }

  /// Cek koneksi sekali saat Home dibuka. Bila online, unggah preferensi
  /// lokal yang lebih baru; bila offline, beri tahu pengguna.
  Future<void> _syncPreferences() async {
    try {
      final uid = ref.read(activeUidProvider);
      if (uid == null || uid == 'mode-uji') return;

      final service = ref.read(userPreferenceServiceProvider);
      final hasLocal = await service.hasLocalData(uid);
      final online = await hasInternetConnection();
      if (!mounted) return;

      if (!online) {
        if (hasLocal) _showOfflinePreferenceMessage();
        return;
      }
      if (!hasLocal) return;

      final uploaded = await service.uploadPending(uid);
      if (uploaded && mounted) ref.invalidate(userPreferencesProvider);
    } catch (error) {
      debugPrint('Sinkron preferensi saat startup gagal: $error');
    }
  }

  void _showOfflinePreferenceMessage() {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text(_offlinePreferenceMessage)));
  }

  @override
  Widget build(BuildContext context) {
    // Tablet / laptop: daftar horizontal diganti grid yang membungkus ke bawah,
    // karena mouse/trackpad kurang nyaman untuk scroll horizontal.
    final wide = context.isMediumUp;
    final now = DateTime.now();
    final user = ref.watch(authProvider);
    final wardrobe = ref.watch(wardrobeProvider);
    final outfits = ref.watch(recommendationsProvider).take(5).toList();
    // Memuat metadata preferensi akun dari lokal/Firebase saat Home dibuka.
    ref.watch(userPreferencesProvider);

    final miniItems = <Widget>[
      for (final g in wardrobe.reversed.take(4))
        _MiniItem(
          g,
          onTap: () => context.push(AppRoutes.clothingDetail, extra: g),
        ),
    ];

    final recommendations = <Widget>[
      for (final o in outfits)
        RecommendationCard(
          title: o.title,
          matchLabel: 'SKOR ${(o.score * 100).round()}',
          score: (o.score * 100).round(),
          description: describeOutfit(o),
          top: o.top,
          bottom: o.bottom,
          onTap: () => context.push(AppRoutes.detail, extra: o),
        ),
    ];

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: context.isExpanded ? 32 : 120),
        child: ContentWidth(
          maxWidth: 1040,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            formatDayDateId(now),
                            style: AppTextStyles.mono(11),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            greetingId(now.hour),
                            style: AppTextStyles.label,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Siap menentukan\noutfit hari ini?',
                            style: AppTextStyles.h1.copyWith(fontSize: 26),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => context.push(AppRoutes.profile),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: AppColors.secondaryBg,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          user?.initials ?? '?',
                          style: AppTextStyles.title,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: HomeHeroBanner(
                  height: wide ? 340 : 400,
                  onCamera: () => context.push(AppRoutes.camera),
                  onGallery: () => _openGallery(context, ref),
                ),
              ),
              const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: SectionHeader(
                  title: 'Lemari Saya',
                  subtitle: wardrobe.isEmpty
                      ? 'Belum ada item'
                      : '${wardrobe.length} item pakaian',
                  actionLabel: 'Lihat Semua',
                  onAction: () => context.go(AppRoutes.wardrobe),
                ),
              ),
              const SizedBox(height: 14),
              if (miniItems.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    'Lemari masih kosong. Foto pakaianmu lewat kamera.',
                    style: AppTextStyles.bodySecondary,
                  ),
                )
              else if (wide)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Wrap(runSpacing: 12, children: miniItems),
                )
              else
                SizedBox(
                  height: 130,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    children: miniItems,
                  ),
                ),
              if (wardrobe.isNotEmpty) ...[
                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _CategorySummary(counts: countByCategory(wardrobe)),
                ),
              ],
              const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: SectionHeader(
                  title: 'Rekomendasi Untukmu',
                  subtitle: 'Dipadukan dari lemarimu',
                  actionLabel: 'Lihat Semua',
                  onAction: () => context.push(AppRoutes.recommendation),
                ),
              ),
              const SizedBox(height: 14),
              if (recommendations.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    'Butuh minimal satu atasan dan satu bawahan di lemari untuk membuat rekomendasi.',
                    style: AppTextStyles.bodySecondary,
                  ),
                )
              else if (wide)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: recommendations,
                  ),
                )
              else
                SizedBox(
                  height: 330,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    children: [
                      for (var i = 0; i < recommendations.length; i++) ...[
                        if (i > 0) const SizedBox(width: 12),
                        recommendations[i],
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniItem extends StatelessWidget {
  const _MiniItem(this.garment, {required this.onTap});
  final Garment garment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 96,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 96,
                width: 96,
                child: GarmentPhoto(
                  imagePath: garment.imagePath,
                  kind: clothingKindOf(garment.garmentType, garment.slot),
                  dark: garment.isDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                garment.title,
                style: AppTextStyles.labelBold,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kartu kecil berisi jumlah item per kategori, mis. "Atasan 4".
class _CategorySummary extends StatelessWidget {
  const _CategorySummary({required this.counts});

  final Map<String, int> counts;

  @override
  Widget build(BuildContext context) {
    final kartu = <Widget>[
      for (final kategori in kategoriHome)
        if ((counts[kategori] ?? 0) > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.secondaryBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${counts[kategori]}',
                  style: AppTextStyles.h2.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 2),
                Text(
                  kategori,
                  style: AppTextStyles.label.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
    ];

    if (kartu.isEmpty) return const SizedBox.shrink();
    return Wrap(spacing: 10, runSpacing: 10, children: kartu);
  }
}

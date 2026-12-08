import 'garment.dart';

/// Outfit dengan pasangan inti atasan-bawahan dan item tambahan opsional.
class Outfit {
  const Outfit({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.top,
    required this.bottom,
    required this.score,
    required this.reasons,
    this.formality,
    this.items = const <Garment>[],
  });

  final String id;
  final String title;
  final String subtitle;
  final Garment top;
  final Garment bottom;

  /// Item tambahan di luar atasan/bawahan. Kosong untuk outfit rekomendasi
  /// lama; diisi saat membuka outfit tersimpan multi-item.
  final List<Garment> items;

  List<Garment> get allItems => items.isEmpty ? <Garment>[top, bottom] : items;

  /// 0..1. Untuk outfit dari model, ini persentil skor pasangan di antara semua kombinasi
  /// atasan-bawahan, bukan probabilitas bahwa outfit ini "benar".
  final double score;

  /// Urutan tetap untuk outfit dari model: warna, formalitas, skor.
  final List<String> reasons;

  /// non_formal | semi_formal | formal. Null untuk outfit placeholder.
  final String? formality;

  int get scorePercent => (score * 100).round();

  // Kunci family di providers.dart memakai Outfit; kesamaan berdasarkan id supaya
  // outfit yang dibangun ulang dengan isi sama tidak memicu pemuatan ulang.
  @override
  bool operator ==(Object other) => other is Outfit && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

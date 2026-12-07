import 'package:flutter/material.dart' show Color;

/// Kosakata pakaian: pemetaan dari kode model/database (bahasa Inggris, snake_case)
/// ke teks yang tampil di UI (bahasa Indonesia). Semua fungsi murni agar mudah diuji.

/// Slot outfit dari jenis pakaian. Harus sama dengan tabel ref_garment_type di fashion_app.db.
const Map<String, String> slotOfType = {
  't_shirt': 'top',
  'longsleeve': 'top',
  'shirt': 'top',
  'polo': 'top',
  'undershirt': 'top',
  'blouse': 'top',
  'top': 'top',
  'body': 'top',
  'hoodie': 'top',
  'pants': 'bottom',
  'shorts': 'bottom',
  'skirt': 'bottom',
  'dress': 'onepiece',
  'outwear': 'outer',
  'blazer': 'outer',
  'shoes': 'shoes',
  'hat': 'headwear',
  'bag': 'bag',
  'accessory': 'accessory',
  'accessories': 'accessory',
  'other': 'accessory',
  'topwear': 'top',
  'bottomwear': 'bottom',
  'one piece': 'onepiece',
  'outerwear': 'outer',
  'footwear': 'shoes',
};

const Map<String, String> _typeLabel = {
  't_shirt': 'Kaos',
  'longsleeve': 'Kaos lengan panjang',
  'shirt': 'Kemeja',
  'polo': 'Polo',
  'undershirt': 'Kaos dalam',
  'blouse': 'Blus',
  'top': 'Atasan',
  'body': 'Bodysuit',
  'hoodie': 'Hoodie',
  'sweater': 'Sweater',
  'pants': 'Celana panjang',
  'shorts': 'Celana pendek',
  'skirt': 'Rok',
  'dress': 'Dress',
  'outwear': 'Luaran',
  'blazer': 'Blazer',
  'shoes': 'Sepatu',
  'hat': 'Topi',
  'bag': 'Tas',
  'accessory': 'Aksesori',
  'accessories': 'Aksesori',
  'other': 'Lainnya',
  'topwear': 'Atasan',
  'bottomwear': 'Bawahan',
  'one piece': 'Terusan',
  'outerwear': 'Luaran',
  'footwear': 'Sepatu',
};

/// Isi tiap kelas model 8 kelas. Ditampilkan agar user tahu jenis apa saja yang termasuk di dalamnya.
const Map<String, String> _labelKeterangan = {
  'accessories': 'sabuk, jam tangan, topi, kacamata, perhiasan',
  'bag': 'tas',
  'bottomwear': 'celana, rok, legging',
  'footwear': 'sepatu, sandal, flat shoes',
  'one piece': 'dress, jumpsuit, romper',
  'other': 'bukan fashion (personal care, home, dll.)',
  'outerwear': 'jaket, blazer, mantel',
  'topwear': 'kaos, kemeja, atasan, sweater',
};

/// Kategori yang dipakai filter lemari. Sepatu memakai kata "Sepatu" agar sama dengan filter di UI.
const Map<String, String> _categoryOfSlot = {
  'top': 'Atasan',
  'bottom': 'Bawahan',
  'onepiece': 'Terusan',
  'outer': 'Luaran',
  'shoes': 'Sepatu',
  'headwear': 'Aksesori',
  'bag': 'Aksesori',
  'accessory': 'Aksesori',
};

const Map<String, String> _slotLabel = {
  'top': 'Atasan',
  'bottom': 'Bawahan',
  'onepiece': 'Terusan',
  'outer': 'Luaran',
  'shoes': 'Sepatu',
  'headwear': 'Topi',
  'bag': 'Tas',
  'accessory': 'Aksesori',
};

const Map<String, String> _styleLabel = {
  'casual': 'Casual',
  'minimalist': 'Minimalis',
  'vintage': 'Vintage',
  'streetwear': 'Streetwear',
  'preppy': 'Preppy',
  'elegant': 'Elegan',
  'commuter': 'Commuter',
  'sporty': 'Sporty',
  'feminine': 'Feminin',
  'unspecified': 'Umum',
};

/// Pilihan style untuk edit atribut pakaian.
final List<String> styleValues = _styleLabel.keys.toList(growable: false);

const Map<String, String> _colorLabel = {
  'black': 'Hitam',
  'white': 'Putih',
  'gray': 'Abu-abu',
  'cream': 'Krem',
  'beige': 'Krem',
  'brown': 'Cokelat',
  'red': 'Merah',
  'maroon': 'Maroon',
  'pink': 'Merah muda',
  'orange': 'Oranye',
  'yellow': 'Kuning',
  'green': 'Hijau',
  'olive': 'Olive',
  'teal': 'Teal',
  'blue': 'Biru',
  'navy': 'Navy',
  'purple': 'Ungu',
  'multicolor': 'Multiwarna',
  'other': 'Lainnya',
};

/// Sama dengan 16 keluarga warna di color_family.dart. Dipakai bila hex dari
/// piksel tidak ada.
const Map<String, int> _colorValue = {
  'black': 0xFF1A1A1A,
  'white': 0xFFF5F5F5,
  'gray': 0xFF808080,
  'cream': 0xFFF2E3C6,
  'beige': 0xFFD8C3A5,
  'brown': 0xFF6B4423,
  'red': 0xFFC62828,
  'maroon': 0xFF7B1F2B,
  'pink': 0xFFE8A0BF,
  'orange': 0xFFE67E22,
  'yellow': 0xFFE6C229,
  'green': 0xFF3E7C4F,
  'olive': 0xFF6B8E23,
  'teal': 0xFF00897B,
  'blue': 0xFF2F5D9E,
  'navy': 0xFF1A237E,
  'purple': 0xFF6A1B9A,
  'multicolor': 0xFF9E9E9E,
  'other': 0xFF9E9E9E,
};

/// Urutan formalitas dari paling santai ke paling resmi.
const List<String> formalityValues = ['non_formal', 'semi_formal', 'formal'];

/// Pilihan occasion yang bisa dikoreksi pengguna. Nilai disimpan dalam
/// bahasa Inggris agar konsisten dengan kolom database dan dataset.
const List<String> occasionValues = [
  'daily',
  'social',
  'business',
  'school',
  'travel',
  'sports',
  'home',
];

const Map<String, String> _occasionLabel = {
  'daily': 'Harian',
  'social': 'Sosial',
  'business': 'Kerja',
  'school': 'Sekolah',
  'travel': 'Perjalanan',
  'sports': 'Olahraga',
  'home': 'Rumah',
};

String occasionLabel(String? occasion) =>
    occasion == null ? '-' : (_occasionLabel[occasion] ?? occasion);

/// Occasion awal dari style/formalitas model. Pengguna tetap bisa
/// menggantinya sebelum menyimpan hasil deteksi.
String occasionForStyle(String? style, {String? formality}) {
  switch (style) {
    case 'sporty':
      return 'sports';
    case 'commuter':
      return 'business';
    case 'preppy':
      return 'school';
    case 'elegant':
    case 'feminine':
      return 'social';
    case 'streetwear':
    case 'casual':
    case 'minimalist':
    case 'vintage':
      return 'daily';
  }
  if (formality == 'formal') return 'business';
  if (formality == 'semi_formal') return 'social';
  return 'daily';
}

const Map<String, int> _formalityLevel = {
  'non_formal': 1,
  'semi_formal': 2,
  'formal': 3,
};

String typeLabel(String? type) => _typeLabel[type] ?? type ?? '-';

String? keteranganLabel(String? label) => _labelKeterangan[label];

/// Kelas "other" pada model berarti objek bukan pakaian, sehingga tidak boleh masuk lemari.
bool isBukanPakaian(String? type) => type == 'other';

/// Kelas model 8 kelas. Bukan nama jenis di database, jadi tidak bisa disimpan sebagai garment_type.
bool isLabelModel(String type) => _labelKeterangan.containsKey(type);

/// Jenis pakaian dari database yang bisa dipilih user untuk tiap kelas model.
/// Hanya memuat jenis yang ada di tabel ref_garment_type agar bisa disimpan ke lemari.
const Map<String, List<String>> _subJenisLabel = {
  'accessories': ['accessory', 'hat'],
  'bag': ['bag'],
  'bottomwear': ['pants', 'skirt', 'shorts'],
  'footwear': ['shoes'],
  'one piece': ['dress'],
  'outerwear': ['outwear', 'blazer'],
  'topwear': ['t_shirt', 'shirt', 'top'],
};

List<String> subJenisOf(String? label) => _subJenisLabel[label] ?? const [];

/// Jenis granular pertama untuk sebuah label model, supaya bisa disimpan ke
/// tabel ref_garment_type (label model 8 kelas tidak ada di tabel itu).
/// Label yang bukan kelas model dikembalikan apa adanya.
String? granularTypeOf(String? label) {
  if (label == null) return null;
  final subs = _subJenisLabel[label];
  return (subs != null && subs.isNotEmpty) ? subs.first : label;
}

String categoryOfSlot(String? slot) => _categoryOfSlot[slot] ?? 'Aksesori';

String slotLabel(String? slot) => _slotLabel[slot] ?? slot ?? '-';

String styleLabel(String? style) =>
    style == null ? '-' : (_styleLabel[style] ?? style);

String colorLabel(String? family) =>
    family == null ? '-' : (_colorLabel[family] ?? family);

Color colorOfFamily(String? family) =>
    Color(_colorValue[family] ?? _colorValue['other']!);

/// Mengubah "#RRGGBB" menjadi Color. Format yang salah jatuh ke abu-abu agar UI tidak crash.
Color colorFromHex(String? hex) {
  if (hex == null) return colorOfFamily('other');
  final clean = hex.replaceFirst('#', '');
  final value = int.tryParse(clean, radix: 16);
  if (clean.length != 6 || value == null) return colorOfFamily('other');
  return Color(0xFF000000 | value);
}

String formalityLabel(String? f) => switch (f) {
  'formal' => 'Formal',
  'semi_formal' => 'Semi formal',
  'non_formal' => 'Non formal',
  _ => '-',
};

/// Formalitas yang lebih rendah di antara dua item. Outfit hanya seformal bagian paling santainya.
String lowerFormality(String? a, String? b) {
  final la = _formalityLevel[a] ?? 1;
  final lb = _formalityLevel[b] ?? 1;
  return formalityValues[(la <= lb ? la : lb) - 1];
}

const List<String> _monthLong = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

const List<String> _monthShort = [
  'JAN',
  'FEB',
  'MAR',
  'APR',
  'MEI',
  'JUN',
  'JUL',
  'AGU',
  'SEP',
  'OKT',
  'NOV',
  'DES',
];

/// "31 Oktober 2026". Tanpa paket intl supaya tidak menambah dependensi.
String formatDateId(DateTime d) =>
    '${d.day} ${_monthLong[d.month - 1]} ${d.year}';

/// "31 OKT 2026", untuk label kecil bergaya mono.
String formatDateShortId(DateTime d) =>
    '${d.day} ${_monthShort[d.month - 1]} ${d.year}';

const List<String> _dayLong = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

/// "Minggu, 1 Nov". Dipakai sebagai label tanggal di beranda.
String formatDayDateId(DateTime d) {
  final m = _monthShort[d.month - 1];
  return '${_dayLong[d.weekday - 1]}, ${d.day} ${m[0]}${m.substring(1).toLowerCase()}';
}

/// Sapaan menurut jam (0..23).
String greetingId(int hour) {
  if (hour < 11) return 'Selamat pagi,';
  if (hour < 15) return 'Selamat siang,';
  if (hour < 18) return 'Selamat sore,';
  return 'Selamat malam,';
}

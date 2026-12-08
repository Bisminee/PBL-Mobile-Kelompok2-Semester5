/// Palet 14 nama warna UI dan pemetaan 16 keluarga internal ke 14 label tabel ML.
///
/// Selaras dengan notebook `ml/notebooks/remapping_warna_sera_z.ipynb`:
/// - 16 keluarga internal (`ColorFamily`): black, white, gray, cream, brown,
///   red, maroon, pink, orange, yellow, green, olive, teal, blue, navy, purple.
/// - 14 palet tampilan UI bahasa Indonesia (`colorPalette14`).
/// - 14 label tabel ML/SQLite (`mlColorFamily14`) untuk `ml_pair_score`,
///   `ml_formality`, dan `ml_style`.
library;

/// Daftar 14 nama warna UI bahasa Indonesia.
const List<String> colorPalette14 = <String>[
  'hitam',
  'putih',
  'abu-abu',
  'krem',
  'cokelat',
  'merah',
  'pink',
  'oranye',
  'kuning',
  'hijau',
  'hijau army',
  'biru muda',
  'navy',
  'ungu',
];

/// Daftar 14 label warna pada tabel ML/SQLite (`ml_pair_score`, `ml_style`, `ml_formality`).
const List<String> mlColorFamily14 = <String>[
  'beige',
  'black',
  'blue',
  'brown',
  'gray',
  'green',
  'multicolor',
  'orange',
  'other',
  'pink',
  'purple',
  'red',
  'white',
  'yellow',
];

const Map<String, String> _colorAliases = <String, String>{
  'grey': 'gray',
  'beige': 'cream',
  'sage': 'olive',
  'army green': 'olive',
  'hijau army': 'olive',
  'denim': 'blue',
  'light blue': 'blue',
  'tosca': 'teal',
  'hitam': 'black',
  'putih': 'white',
  'abu-abu': 'gray',
  'krem': 'cream',
  'cokelat': 'brown',
  'merah': 'red',
  'merah muda': 'pink',
  'oranye': 'orange',
  'kuning': 'yellow',
  'hijau': 'green',
  'biru muda': 'blue',
  'ungu': 'purple',
};

const Map<String, String> _dbFamilyByCanonical = <String, String>{
  'black': 'black',
  'white': 'white',
  'gray': 'gray',
  'cream': 'beige',
  'brown': 'brown',
  'red': 'red',
  'maroon': 'red',
  'pink': 'pink',
  'orange': 'orange',
  'yellow': 'yellow',
  'green': 'green',
  'olive': 'green',
  'teal': 'blue',
  'blue': 'blue',
  'navy': 'blue',
  'purple': 'purple',
  'other': 'other',
  'multicolor': 'multicolor',
};

/// Normalisasi input warna (alias lama, label UI, atau kode internal) ke kunci
/// 16 keluarga internal. Input kosong/null dikembalikan sebagai `'other'`.
String canonicalColorKey(String? family) {
  final raw = (family ?? '').trim().toLowerCase();
  if (raw.isEmpty) return 'other';
  return _colorAliases[raw] ?? raw;
}

/// Pemetaan 16 keluarga warna internal ke 14 label tabel ML/SQLite.
///
/// Nilai yang tidak dikenal otomatis dipetakan ke `'other'` agar query ke
/// `ml_pair_score` tidak pernah gagal.
String databaseFamilyForColor(String? family) {
  final canonical = canonicalColorKey(family);
  return _dbFamilyByCanonical[canonical] ?? 'other';
}

/// Ekspresi SQL `CASE` untuk memetakan kolom 16 keluarga warna ke 14 label ML.
String sqlColorFamilyCase(String column) {
  final cases = <String>[];
  _dbFamilyByCanonical.forEach((key, dbFamily) {
    if (key != dbFamily) {
      cases.add("WHEN $column = '$key' THEN '$dbFamily'");
    }
  });
  return 'CASE $column ${cases.join(' ')} ELSE $column END';
}

/// Nama tampilan bahasa Indonesia dari palet 14 warna untuk satu keluarga warna.
///
/// Keluarga yang tidak dikenal tetap dikembalikan apa adanya agar tidak
/// menghilangkan informasi, tetapi UI sebaiknya memakai [colorPalette14].
String paletteNameForFamily(String family) {
  switch (family.trim().toLowerCase()) {
    case 'black':
    case 'hitam':
      return 'hitam';
    case 'white':
    case 'putih':
      return 'putih';
    case 'gray':
    case 'grey':
    case 'abu-abu':
      return 'abu-abu';
    case 'cream':
    case 'beige':
    case 'krem':
      return 'krem';
    case 'brown':
    case 'cokelat':
      return 'cokelat';
    case 'red':
    case 'maroon':
    case 'merah':
      return 'merah';
    case 'pink':
    case 'merah muda':
      return 'pink';
    case 'orange':
    case 'oranye':
      return 'oranye';
    case 'yellow':
    case 'kuning':
      return 'kuning';
    case 'green':
    case 'hijau':
      return 'hijau';
    case 'olive':
    case 'sage':
    case 'army green':
    case 'hijau army':
      return 'hijau army';
    case 'teal':
    case 'tosca':
    case 'blue':
    case 'denim':
    case 'light blue':
    case 'biru muda':
      return 'biru muda';
    case 'navy':
      return 'navy';
    case 'purple':
    case 'ungu':
      return 'ungu';
    default:
      return family;
  }
}

/// True bila [name] termasuk palet 14 warna UI.
bool isPaletteName(String name) => colorPalette14.contains(name);

/// True bila [name] termasuk 14 label warna tabel ML/SQLite.
bool isMlColorFamily(String name) => mlColorFamily14.contains(name);

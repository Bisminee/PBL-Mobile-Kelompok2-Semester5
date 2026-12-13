// lib/services/color_extractor.dart
// Ekstraksi warna dominan berbasis CIELAB LCh terkalibrasi (validasi M6.2).
// Murni Dart (tanpa dart:ui) agar aman dijalankan di dalam Isolate via compute().
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:image/image.dart' as img;

import 'color_palette.dart';

class ColorResult {
  /// Salah satu dari 16 keluarga warna internal (`black`, `white`, `gray`,
  /// `cream`, `brown`, `red`, `maroon`, `pink`, `orange`, `yellow`, `green`,
  /// `olive`, `teal`, `blue`, `navy`, `purple`) atau `'other'`.
  final String family;

  /// Rata-rata RGB piksel pada keluarga warna dominan dalam format `#rrggbb`.
  final String hex;

  /// Komposisi proporsi piksel 0..1 per keluarga warna (untuk color_composition_bar.dart).
  final Map<String, double> share;

  ColorResult(this.family, this.hex, this.share);

  /// Nama warna tampilan bahasa Indonesia dari palet 14 warna.
  String get paletteName => paletteNameForFamily(family);

  /// Nama warna 14 label tabel ML/SQLite (`ml_pair_score`, `ml_formality`, `ml_style`).
  String get databaseFamily => databaseFamilyForColor(family);
}

class _LabPoint {
  final double l;
  final double a;
  final double b;
  const _LabPoint(this.l, this.a, this.b);
}

class _ChromaticPrototype {
  final String key;
  final _LabPoint lab;
  const _ChromaticPrototype(this.key, this.lab);
}

// 13 titik acuan warna kromatik CIELAB terkalibrasi untuk kain pada pencahayaan kamera/studio.
// 3 warna netral (white, gray, black) dipilah lebih dulu via zona chroma C* < 7.2.
final List<_ChromaticPrototype> _chromaticPrototypes = <_ChromaticPrototype>[
  _ChromaticPrototype('cream', _hexToLab(0xEAE0CC)),
  _ChromaticPrototype('brown', _hexToLab(0x6B4423)),
  _ChromaticPrototype('red', _hexToLab(0xC62828)),
  _ChromaticPrototype('maroon', _hexToLab(0x7D2936)),
  _ChromaticPrototype('pink', _hexToLab(0xE59AB0)),
  _ChromaticPrototype('orange', _hexToLab(0xE07A28)),
  _ChromaticPrototype('yellow', _hexToLab(0xE2BE32)),
  _ChromaticPrototype('green', _hexToLab(0x3E7C4F)),
  _ChromaticPrototype('olive', _hexToLab(0x748668)),
  _ChromaticPrototype('teal', _hexToLab(0x1E7F78)),
  _ChromaticPrototype('blue', _hexToLab(0x3F6DB5)),
  _ChromaticPrototype('navy', _hexToLab(0x23335C)),
  _ChromaticPrototype('purple', _hexToLab(0x856AA2)),
];

_LabPoint _hexToLab(int rgbHex) {
  final r = (rgbHex >> 16) & 0xFF;
  final g = (rgbHex >> 8) & 0xFF;
  final b = rgbHex & 0xFF;
  return _rgbToLab(r, g, b);
}

double _srgbChannelToLinear(int channel) {
  final c = channel / 255.0;
  if (c <= 0.04045) return c / 12.92;
  return math.pow((c + 0.055) / 1.055, 2.4).toDouble();
}

double _labPivot(double t) {
  const delta = 6.0 / 29.0;
  if (t > delta * delta * delta) {
    return math.pow(t, 1.0 / 3.0).toDouble();
  }
  return t / (3.0 * delta * delta) + 4.0 / 29.0;
}

/// Konversi sRGB (0..255) ke CIELAB D65 (L*: 0..100, a*, b*).
_LabPoint _rgbToLab(int r, int g, int b) {
  final rl = _srgbChannelToLinear(r);
  final gl = _srgbChannelToLinear(g);
  final bl = _srgbChannelToLinear(b);

  final x = 0.4124564 * rl + 0.3575761 * gl + 0.1804375 * bl;
  final y = 0.2126729 * rl + 0.7151522 * gl + 0.0721750 * bl;
  final z = 0.0193339 * rl + 0.1191920 * gl + 0.9503041 * bl;

  final fx = _labPivot(x / 0.95047);
  final fy = _labPivot(y / 1.00000);
  final fz = _labPivot(z / 1.08883);

  final l = 116.0 * fy - 16.0;
  final a = 500.0 * (fx - fy);
  final bb = 200.0 * (fy - fz);
  return _LabPoint(l, a, bb);
}

/// Memetakan satu piksel RGB (0..255) ke salah satu dari 16 keluarga warna
/// internal memakai zona netral/kromatik CIELAB LCh terkalibrasi.
String rgbToFamily(int r, int g, int b) {
  final lab = _rgbToLab(r, g, b);
  final c = math.sqrt(lab.a * lab.a + lab.b * lab.b);

  // 1. Zona akromatik / netral (Chroma C* < 7.2)
  if (c < 7.2) {
    if (lab.l >= 87.5) return 'white';
    if (lab.l <= 24.0) return 'black';
    return 'gray';
  }

  // 2. Zona kromatik (Chroma C* >= 7.2) dengan bobot sumbu a*, b* = 2.2
  const chromaWeight = 2.2;
  var bestKey = 'gray';
  var bestDist2 = double.infinity;

  for (final proto in _chromaticPrototypes) {
    final key = proto.key;

    // Batas domain fisik warna kain:
    if (key == 'navy' && lab.l >= 35.0) continue;
    if (key == 'cream' && !(lab.b > 6.5 && lab.a < 4.5 && lab.l > 68.0)) {
      continue;
    }
    if (key == 'purple' && r <= g + 2) continue;

    final dl = lab.l - proto.lab.l;
    final da = (lab.a - proto.lab.a) * chromaWeight;
    final db = (lab.b - proto.lab.b) * chromaWeight;
    final dist2 = dl * dl + da * da + db * db;

    if (dist2 < bestDist2) {
      bestDist2 = dist2;
      bestKey = key;
    }
  }

  return bestKey;
}

bool _isSkinPixel(int r, int g, int b) {
  final y = 0.299 * r + 0.587 * g + 0.114 * b;
  if (y < 80) return false;
  final cr = ((r - y) * 0.713 + 128.0).round();
  final cb = ((b - y) * 0.564 + 128.0).round();
  return cr >= 133 &&
      cr <= 173 &&
      cb >= 77 &&
      cb <= 127 &&
      r > g + 8 &&
      g > b + 4 &&
      r > b + 15;
}

/// Panggil lewat compute() / Isolate supaya UI tidak patah: compute(extractColor, bytes)
ColorResult extractColor(Uint8List imageBytes) {
  final src = img.decodeImage(imageBytes);
  if (src == null) return ColorResult('other', '#9E9E9E', const {});

  final small = img.copyResize(src, width: 96);
  // Fokus area tengah-atas (dada baju / bagian utama produk) agar tepi & celana tidak mendominasi
  final x0 = (small.width * 0.32).round();
  final x1 = (small.width * 0.68).round();
  final y0 = (small.height * 0.22).round();
  final y1 = (small.height * 0.54).round();

  final validPixels = <(int, int, int)>[];
  final nonSkinPixels = <(int, int, int)>[];
  var cropCount = 0;
  var pureWhiteBgCount = 0;

  for (var y = y0; y < y1; y++) {
    for (var x = x0; x < x1; x++) {
      final px = small.getPixel(x, y);
      final r = px.r.toInt();
      final g = px.g.toInt();
      final b = px.b.toInt();
      cropCount++;

      final minChannel = math.min(r, math.min(g, b));
      final isPureWhiteBg = minChannel >= 249;
      if (isPureWhiteBg) pureWhiteBgCount++;

      final isSkin = _isSkinPixel(r, g, b);
      if (!isSkin) {
        nonSkinPixels.add((r, g, b));
        if (!isPureWhiteBg) {
          validPixels.add((r, g, b));
        }
      }
    }
  }

  if (cropCount == 0) return ColorResult('other', '#9E9E9E', const {});

  List<(int, int, int)> pixelsToVote = validPixels;
  if (validPixels.length < (0.12 * cropCount).floor()) {
    // Jika >80% area adalah putih terang tanpa warna lain, pakaian memang putih
    if (pureWhiteBgCount > 0.80 * cropCount) {
      return ColorResult('white', '#f5f5f5', const {'white': 1.0});
    }
    pixelsToVote = nonSkinPixels;
  }

  if (pixelsToVote.isEmpty) {
    return ColorResult('other', '#9E9E9E', const {});
  }

  final count = <String, int>{};
  final sumR = <String, int>{};
  final sumG = <String, int>{};
  final sumB = <String, int>{};
  var total = 0;

  for (final (r, g, b) in pixelsToVote) {
    final f = rgbToFamily(r, g, b);
    count[f] = (count[f] ?? 0) + 1;
    sumR[f] = (sumR[f] ?? 0) + r;
    sumG[f] = (sumG[f] ?? 0) + g;
    sumB[f] = (sumB[f] ?? 0) + b;
    total++;
  }

  if (total == 0) return ColorResult('other', '#9E9E9E', const {});

  final top = count.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  final n = count[top]!;
  String h2(int v) => v.toRadixString(16).padLeft(2, '0');
  final hex =
      '#${h2(sumR[top]! ~/ n)}${h2(sumG[top]! ~/ n)}${h2(sumB[top]! ~/ n)}';

  return ColorResult(top, hex, {
    for (final e in count.entries) e.key: e.value / total,
  });
}


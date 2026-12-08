// lib/services/color_extractor.dart
// Warna dominan dari PIKSEL (bukan ML). Dipakai karena YOLO11n-cls hanya memprediksi jenis pakaian.
// Hanya area tengah 50% yang dihitung supaya latar belakang foto tidak mendominasi.
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:image/image.dart' as img;

import 'color_palette.dart';

class ColorResult {
  final String family; // salah satu 16 keluarga kanonik atau multicolor
  final String hex; // rata-rata RGB piksel di keluarga dominan
  final Map<String, double>
  share; // komposisi 0..1 (untuk color_composition_bar.dart)
  ColorResult(this.family, this.hex, this.share);

  /// Nama warna tampilan dari palet yang tersedia.
  String get paletteName => paletteNameForFamily(family);
}

/// Ambang batas aturan multicolor: warna teratas harus mencakup minimal 60%
/// piksel, dan warna kedua minimal 25% agar dianggap pola dua warna.
const double dominantColorShare = 0.60;
const double secondaryColorShare = 0.25;

String rgbToFamily(int r, int g, int b) {
  final rf = r / 255, gf = g / 255, bf = b / 255;
  final mx = math.max(rf, math.max(gf, bf)),
      mn = math.min(rf, math.min(gf, bf));
  final v = mx, d = mx - mn, s = mx == 0 ? 0.0 : d / mx;
  double h = 0;
  if (d != 0) {
    if (mx == rf) {
      h = 60 * (((gf - bf) / d) % 6);
    } else if (mx == gf) {
      h = 60 * (((bf - rf) / d) + 2);
    } else {
      h = 60 * (((rf - gf) / d) + 4);
    }
  }
  if (h < 0) h += 360;

  if (v < 0.20) return 'black';
  if (s < 0.12) return v > 0.85 ? 'white' : (v < 0.30 ? 'black' : 'gray');

  // Krem adalah netral terang dengan sedikit hue hangat.
  if (s < 0.30 && (h >= 20 && h < 70) && v > 0.65) return 'cream';

  if (h < 15 || h >= 345) {
    if (v < 0.55 && s > 0.45) return 'maroon';
    return (s < 0.45 && v > 0.75) ? 'pink' : (v < 0.45 ? 'brown' : 'red');
  }
  if (h < 45) {
    if (v < 0.55) return 'brown';
    return s < 0.40 ? 'cream' : 'orange';
  }
  if (h < 70) {
    if (s < 0.35) return 'cream';
    if (v < 0.75) return 'olive';
    return 'yellow';
  }
  if (h < 100) return 'olive';
  if (h < 160) return 'green';
  if (h < 200) return 'teal';
  if (h < 260) {
    if (v < 0.55) return 'navy';
    return 'blue';
  }
  if (h < 300) return 'purple';
  return 'pink';
}

/// Panggil lewat compute() / Isolate supaya UI tidak patah: compute(extractColor, bytes)
ColorResult extractColor(Uint8List imageBytes) {
  final src = img.decodeImage(imageBytes);
  if (src == null) return ColorResult('other', '#9E9E9E', const {});
  final small = img.copyResize(src, width: 96);
  final x0 = (small.width * .25).round(), x1 = (small.width * .75).round();
  final y0 = (small.height * .25).round(), y1 = (small.height * .75).round();
  final count = <String, int>{},
      sumR = <String, int>{},
      sumG = <String, int>{},
      sumB = <String, int>{};
  var total = 0;
  for (var y = y0; y < y1; y++) {
    for (var x = x0; x < x1; x++) {
      final px = small.getPixel(x, y);
      final r = px.r.toInt(), g = px.g.toInt(), b = px.b.toInt();
      final f = rgbToFamily(r, g, b);
      count[f] = (count[f] ?? 0) + 1;
      sumR[f] = (sumR[f] ?? 0) + r;
      sumG[f] = (sumG[f] ?? 0) + g;
      sumB[f] = (sumB[f] ?? 0) + b;
      total++;
    }
  }
  if (total == 0) return ColorResult('other', '#9E9E9E', const {});
  final ranked = count.entries.toList()
    ..sort((a, b) {
      final byCount = b.value.compareTo(a.value);
      return byCount != 0 ? byCount : a.key.compareTo(b.key);
    });
  final top = ranked.first;
  final topShare = top.value / total;
  final secondShare = ranked.length > 1 ? ranked[1].value / total : 0.0;
  final isMulticolor =
      topShare < dominantColorShare && secondShare >= secondaryColorShare;
  final family = isMulticolor ? 'multicolor' : top.key;
  String h2(int v) => v.toRadixString(16).padLeft(2, '0');
  final n = isMulticolor ? total : top.value;
  final r = isMulticolor
      ? sumR.values.fold<int>(0, (a, b) => a + b)
      : sumR[top.key]!;
  final g = isMulticolor
      ? sumG.values.fold<int>(0, (a, b) => a + b)
      : sumG[top.key]!;
  final b = isMulticolor
      ? sumB.values.fold<int>(0, (a, b) => a + b)
      : sumB[top.key]!;
  final hex = '#${h2(r ~/ n)}${h2(g ~/ n)}${h2(b ~/ n)}';
  return ColorResult(family, hex, {
    for (final e in ranked) e.key: e.value / total,
  });
}

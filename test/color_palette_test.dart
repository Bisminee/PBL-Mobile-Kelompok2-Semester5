import 'package:flutter_test/flutter_test.dart';
import 'package:sera_z/services/color_extractor.dart';
import 'package:sera_z/services/color_family.dart';
import 'package:sera_z/services/color_palette.dart';

void main() {
  group('Palet 14 warna UI & 14 label tabel ML', () {
    test('berisi 14 nama UI unik dan 14 label ML unik', () {
      expect(colorPalette14.length, 14);
      expect(colorPalette14.toSet().length, 14);

      expect(mlColorFamily14.length, 14);
      expect(mlColorFamily14.toSet().length, 14);
    });

    test('seluruh 16 keluarga internal memetakan ke palet UI dan tabel ML', () {
      for (final family in ColorFamily.values) {
        expect(isPaletteName(family.paletteName), isTrue, reason: family.key);
        expect(isMlColorFamily(family.databaseFamily), isTrue, reason: family.key);
      }
    });

    test('keputusan pemetaan warna khusus selaras dengan remapping_warna_sera_z', () {
      expect(databaseFamilyForColor('cream'), 'beige');
      expect(databaseFamilyForColor('maroon'), 'red');
      expect(databaseFamilyForColor('olive'), 'green');
      expect(databaseFamilyForColor('teal'), 'blue');
      expect(databaseFamilyForColor('navy'), 'blue');

      expect(paletteNameForFamily('cream'), 'krem');
      expect(paletteNameForFamily('maroon'), 'merah');
      expect(paletteNameForFamily('olive'), 'hijau army');
      expect(paletteNameForFamily('teal'), 'biru muda');
      expect(paletteNameForFamily('navy'), 'navy');
    });

    test('normalisasi alias dan nilai tidak dikenal ke other', () {
      expect(canonicalColorKey('beige'), 'cream');
      expect(canonicalColorKey('grey'), 'gray');
      expect(canonicalColorKey('sage'), 'olive');
      expect(canonicalColorKey('hijau army'), 'olive');
      expect(canonicalColorKey('denim'), 'blue');
      expect(canonicalColorKey('BIRU MUDA'), 'blue');
      expect(canonicalColorKey(''), 'other');
      expect(canonicalColorKey(null), 'other');

      expect(databaseFamilyForColor('tidak_ada'), 'other');
      expect(databaseFamilyForColor('multicolor'), 'multicolor');
      expect(databaseFamilyForColor(null), 'other');
    });

    test('sqlColorFamilyCase menghasilkan ekspresi SQL CASE yang lengkap', () {
      final expr = sqlColorFamilyCase('w.color_family');
      expect(expr, contains("WHEN w.color_family = 'cream' THEN 'beige'"));
      expect(expr, contains("WHEN w.color_family = 'maroon' THEN 'red'"));
      expect(expr, contains("WHEN w.color_family = 'olive' THEN 'green'"));
      expect(expr, contains("WHEN w.color_family = 'teal' THEN 'blue'"));
      expect(expr, contains("WHEN w.color_family = 'navy' THEN 'blue'"));
    });

    test('ColorResult memetakan family ke paletteName dan databaseFamily', () {
      final navy = ColorResult('navy', '#23335c', const {'navy': 1.0});
      expect(navy.paletteName, 'navy');
      expect(navy.databaseFamily, 'blue');

      final maroon = ColorResult('maroon', '#7d2936', const {'maroon': 1.0});
      expect(maroon.paletteName, 'merah');
      expect(maroon.databaseFamily, 'red');

      final fallback = ColorResult('other', '#9E9E9E', const {});
      expect(fallback.paletteName, 'other');
      expect(fallback.databaseFamily, 'other');
    });
  });
}

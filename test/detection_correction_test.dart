import 'package:flutter_test/flutter_test.dart';
import 'package:sera_z/services/garment_classifier.dart';
import 'package:sera_z/services/outfit_engine.dart';

Detection _deteksi() => const Detection(
  type: 'shirt',
  slot: 'top',
  color: 'blue',
  colorHex: '#1E88E5',
  formality: 'semi_formal',
  confidence: 0.9,
  alternatives: [Prediction('tshirt', 0.05)],
  styles: [
    {'style': 'casual', 'p': 0.6},
  ],
  colorShare: {'blue': 1.0},
);

void main() {
  group('koreksi style dan warna', () {
    test('style manual menggantikan style model', () {
      final d = _deteksi().copyWith(manualStyle: 'minimalist');
      expect(d.topStyle, 'minimalist');
      expect(_deteksi().topStyle, 'casual');
    });

    test('style manual tetap saat jenis berubah', () {
      final d = _deteksi()
          .copyWith(manualStyle: 'minimalist')
          .copyWith(type: 'tshirt');
      expect(d.topStyle, 'minimalist');
    });

    test(
      'style manual tetap saat warna diganti dan style model dihitung ulang',
      () {
        final d = _deteksi()
            .copyWith(manualStyle: 'minimalist')
            .copyWith(
              color: 'maroon',
              colorHex: '#7B1F2B',
              styles: [
                {'style': 'classic', 'p': 0.7},
              ],
            );
        expect(d.color, 'maroon');
        expect(d.colorHex, '#7B1F2B');
        expect(d.topStyle, 'minimalist');
        expect(d.styles.first['style'], 'classic');
      },
    );

    test('tanpa style manual, style diambil dari model', () {
      final d = _deteksi().copyWith(color: 'maroon', colorHex: '#7B1F2B');
      expect(d.topStyle, 'casual');
    });

    test('occasion manual tetap saat jenis dan warna berubah', () {
      final d = _deteksi()
          .copyWith(occasion: 'business', manualOccasion: 'business')
          .copyWith(type: 'tshirt', color: 'maroon');

      expect(d.occasion, 'business');
      expect(d.manualOccasion, 'business');
    });

    test('occasion default harian bila belum dipilih', () {
      expect(_deteksi().occasion, 'daily');
    });
  });
}

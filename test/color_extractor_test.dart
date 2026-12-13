import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sera_z/services/color_extractor.dart';

Uint8List _encodeSolid(int width, int height, int r, int g, int b) {
  final image = img.Image(width: width, height: height);
  for (final pixel in image) {
    pixel
      ..r = r
      ..g = g
      ..b = b;
  }
  return Uint8List.fromList(img.encodePng(image));
}

void main() {
  group('rgbToFamily (CIELAB LCh terkalibrasi)', () {
    test('zona akromatik memilah black, gray, dan white berdasarkan L*', () {
      expect(rgbToFamily(20, 20, 22), 'black');
      expect(rgbToFamily(128, 128, 130), 'gray');
      expect(rgbToFamily(195, 195, 198), 'gray');
      expect(rgbToFamily(236, 236, 238), 'white');
      expect(rgbToFamily(255, 255, 255), 'white');
    });

    test('membedakan 16 keluarga warna kain termasuk navy, maroon, olive, teal, cream', () {
      expect(rgbToFamily(234, 224, 204), 'cream');
      expect(rgbToFamily(107, 68, 35), 'brown');
      expect(rgbToFamily(198, 40, 40), 'red');
      expect(rgbToFamily(125, 41, 54), 'maroon');
      expect(rgbToFamily(229, 154, 176), 'pink');
      expect(rgbToFamily(224, 122, 40), 'orange');
      expect(rgbToFamily(226, 190, 50), 'yellow');
      expect(rgbToFamily(62, 124, 79), 'green');
      expect(rgbToFamily(116, 134, 104), 'olive');
      expect(rgbToFamily(30, 127, 120), 'teal');
      expect(rgbToFamily(63, 109, 181), 'blue');
      expect(rgbToFamily(35, 51, 92), 'navy');
      expect(rgbToFamily(133, 106, 162), 'purple');
    });
  });

  group('extractColor', () {
    test('mengembalikan fallback other saat byte gambar tidak valid', () {
      final res = extractColor(Uint8List.fromList([0, 1, 2, 3]));
      expect(res.family, 'other');
      expect(res.hex, '#9E9E9E');
      expect(res.share, isEmpty);
      expect(res.paletteName, 'other');
      expect(res.databaseFamily, 'other');
    });

    test('mengekstrak warna navy dan memetakannya ke blue untuk database ML', () {
      final bytes = _encodeSolid(60, 80, 35, 51, 92);
      final res = extractColor(bytes);

      expect(res.family, 'navy');
      expect(res.hex, '#23335c');
      expect(res.paletteName, 'navy');
      expect(res.databaseFamily, 'blue');
      expect(res.share['navy'], closeTo(1.0, 1e-9));
    });

    test('menyaring latar studio putih murni tanpa menghapus baju putih', () {
      // Kemeja putih dengan lipatan/bayangan kain (RGB 232,232,235) di atas latar putih murni (255,255,255)
      final shadedWhite = _encodeSolid(60, 80, 232, 232, 235);
      final resShaded = extractColor(shadedWhite);
      expect(resShaded.family, 'white');
      expect(resShaded.databaseFamily, 'white');

      // Kemeja putih sangat terang (RGB 254,254,254) tetap dikenali sebagai white
      final brightWhite = _encodeSolid(60, 80, 254, 254, 254);
      final resBright = extractColor(brightWhite);
      expect(resBright.family, 'white');
      expect(resBright.databaseFamily, 'white');
    });

    test('memfokuskan area dada/tengah dan menyaring piksel kulit', () {
      // Gambar 96x100: latar putih, kulit di bagian atas (y < 22), baju maroon di dada (y: 22..54), celana hitam di bawah (y >= 55)
      final image = img.Image(width: 96, height: 100);
      for (var y = 0; y < 100; y++) {
        for (var x = 0; x < 96; x++) {
          final px = image.getPixel(x, y);
          if (x < 30 || x >= 66) {
            px
              ..r = 255
              ..g = 255
              ..b = 255;
          } else if (y < 22) {
            px
              ..r = 215
              ..g = 175
              ..b = 148; // kulit
          } else if (y < 55) {
            px
              ..r = 125
              ..g = 41
              ..b = 54; // baju maroon
          } else {
            px
              ..r = 20
              ..g = 20
              ..b = 22; // celana hitam
          }
        }
      }

      final res = extractColor(Uint8List.fromList(img.encodePng(image)));
      expect(res.family, 'maroon');
      expect(res.paletteName, 'merah');
      expect(res.databaseFamily, 'red');
    });
  });
}

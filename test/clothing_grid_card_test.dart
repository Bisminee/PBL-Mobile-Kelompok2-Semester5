import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sera_z/widgets/common/clothing_thumb.dart';
import 'package:sera_z/widgets/wardrobe/clothing_grid_card.dart';

void main() {
  testWidgets('kartu lemari tidak menampilkan karakter Â', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 200,
            height: 280,
            child: ClothingGridCard(
              name: 'Kaos Hitam',
              category: 'Atasan',
              colorName: 'Hitam',
              colorValue: Color(0xFF1A1A1A),
              kind: ClothingKind.top,
              dark: true,
            ),
          ),
        ),
      ),
    );

    expect(find.textContaining('Â'), findsNothing);
    expect(find.textContaining('·'), findsOneWidget);
  });
}

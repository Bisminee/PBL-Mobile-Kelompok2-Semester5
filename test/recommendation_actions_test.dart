import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sera_z/models/garment.dart';
import 'package:sera_z/models/outfit.dart';
import 'package:sera_z/screens/outfit/recommendation_screen.dart';
import 'package:sera_z/services/providers.dart';
import 'package:sera_z/services/recommender.dart';

Garment _garment(int id, String type, String slot, String color) =>
    Garment.fromRow({
      'id': id,
      'garment_type': type,
      'slot': slot,
      'color_family': color,
      'formality': 'non_formal',
      'style': 'casual',
    });

void main() {
  testWidgets('tombol filter membuka pilihan formalitas', (tester) async {
    final top = _garment(1, 't_shirt', 'top', 'black');
    final bottom = _garment(2, 'pants', 'bottom', 'blue');
    final outfit = Outfit(
      id: '1-2',
      title: 'Hitam + Biru',
      subtitle: 'Non formal',
      top: top,
      bottom: bottom,
      score: 0.8,
      formality: 'non_formal',
      reasons: const ['Warna netral.'],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          engineProvider.overrideWithValue(null),
          recommendationGroupsProvider.overrideWithValue([
            RecommendationGroup(anchor: top, outfits: [outfit]),
          ]),
          savedOutfitsProvider.overrideWith((ref) async => const []),
        ],
        child: const MaterialApp(home: RecommendationScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();

    expect(find.text('Semua formalitas'), findsOneWidget);
    expect(find.text('Non formal'), findsWidgets);
    expect(find.text('Formal'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}

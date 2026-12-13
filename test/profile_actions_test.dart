import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sera_z/screens/profile/profile_screen.dart';

Future<void> _pumpProfile(WidgetTester tester) async {
  await tester.pumpWidget(
    const ProviderScope(child: MaterialApp(home: ProfileScreen())),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Admin Panel tidak ada di aplikasi mobile', (tester) async {
    await _pumpProfile(tester);

    expect(find.text('Admin Panel'), findsNothing);
    expect(find.text('ADMIN'), findsNothing);
  });

  testWidgets('menu About membuka dialog informasi', (tester) async {
    await _pumpProfile(tester);

    final about = find.text('About Sera-Z');
    await tester.scrollUntilVisible(about, 250);
    await tester.tap(about);
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Tutup'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final tombol in ['Batal', 'Simpan']) {
    testWidgets('dialog Edit Profil ditutup lewat $tombol tanpa error', (
      tester,
    ) async {
      await _pumpProfile(tester);

      final edit = find.text('Edit Profile');
      await tester.scrollUntilVisible(edit, 250);
      await tester.tap(edit);
      await tester.pumpAndSettle();
      expect(find.text('Edit Profil'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Nama Baru');
      await tester.tap(find.text(tombol));
      await tester.pumpAndSettle();

      expect(find.text('Edit Profil'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('menu Appearance membuka pilihan tema', (tester) async {
    await _pumpProfile(tester);

    final appearance = find.text('Appearance');
    await tester.scrollUntilVisible(appearance, 250);
    await tester.tap(appearance);
    await tester.pumpAndSettle();

    expect(find.text('Terang'), findsWidgets);
    expect(find.text('Gelap'), findsOneWidget);
    expect(find.text('Belum tersedia di versi ini'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

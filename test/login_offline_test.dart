import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sera_z/screens/auth/login_screen.dart';
import 'package:sera_z/services/network_check.dart';

void main() {
  group('hasInternetConnection', () {
    test('true bila alamat ditemukan', () async {
      final online = await hasInternetConnection(
        lookup: (_) async => [InternetAddress('142.250.4.84')],
      );
      expect(online, isTrue);
    });

    test('false bila pencarian alamat gagal', () async {
      final online = await hasInternetConnection(
        lookup: (_) async => throw const SocketException('offline'),
      );
      expect(online, isFalse);
    });

    test('false bila pencarian alamat terlalu lama', () async {
      final online = await hasInternetConnection(
        lookup: (_) => Future.delayed(
          const Duration(seconds: 1),
          () => [InternetAddress('142.250.4.84')],
        ),
        timeout: const Duration(milliseconds: 10),
      );
      expect(online, isFalse);
    });
  });

  testWidgets('login tanpa internet menampilkan pesan', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: LoginScreen(connectionCheck: () async => false),
        ),
      ),
    );
    await tester.pump();

    final tombol = find.text('Masuk dengan Google');
    await tester.ensureVisible(tombol);
    await tester.tap(tombol);
    await tester.pumpAndSettle();

    expect(find.text(pesanTanpaInternet), findsOneWidget);
  });
}

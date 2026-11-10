import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sera_z/config/admin_access.dart';
import 'package:sera_z/config/app_router.dart';
import 'package:sera_z/config/app_routes.dart';
import 'package:sera_z/services/auth_listenable.dart';
import 'package:sera_z/services/local_db.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  tearDown(() {
    AdminAccess.debugOverride = null;
    AdminAccess.reset();
    authListenable.setSignedIn(false);
  });

  test('migrasi database dari versi 5 ke versi 6 mempertahankan data user & 16 warna', () async {
    final db = await databaseFactory.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 5,
        onConfigure: (d) => d.execute('PRAGMA foreign_keys = ON'),
        onCreate: (d, _) async {
          await d.execute(
            'CREATE TABLE ref_color ('
            'color_family TEXT PRIMARY KEY, hex TEXT)',
          );
          for (final c in [
            'black', 'white', 'gray', 'beige', 'cream', 'brown',
            'red', 'maroon', 'orange', 'yellow', 'green', 'olive',
            'teal', 'blue', 'navy', 'purple', 'pink',
          ]) {
            await d.insert('ref_color', {'color_family': c, 'hex': '#111111'});
          }
          await d.execute(
            'CREATE TABLE wardrobe_item ('
            'id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'owner_uid TEXT NOT NULL, '
            'image_path TEXT NOT NULL, '
            'garment_type TEXT NOT NULL, '
            'slot TEXT NOT NULL, '
            'color_family TEXT NOT NULL, '
            'color_hex TEXT, '
            'detection_conf REAL NOT NULL, '
            'formality TEXT NOT NULL, '
            'style TEXT)',
          );
          await d.insert('wardrobe_item', {
            'owner_uid': 'user-a',
            'image_path': '/tmp/baju.jpg',
            'garment_type': 'tshirt',
            'slot': 'top',
            'color_family': 'navy',
            'color_hex': '#1A237E',
            'detection_conf': 0.95,
            'formality': 'non_formal',
            'style': 'casual',
          });
          await d.execute(
            'CREATE TABLE app_preference ('
            'owner_uid TEXT NOT NULL, '
            'key TEXT NOT NULL, '
            'value TEXT NOT NULL, '
            'PRIMARY KEY (owner_uid, key))',
          );
          await d.insert('app_preference', {
            'owner_uid': 'user-a',
            'key': 'gender',
            'value': 'female',
          });
        },
      ),
    );

    // Jalankan upgrade v5 -> v6
    await LocalDb.openOptions.onUpgrade!(db, 5, 6);
    await db.setVersion(6);

    final localDb = LocalDb.withDatabase(db);
    await localDb.ensureMasterSeeded();

    // 1. Data wardrobe user-a tidak hilang
    final items = await localDb.wardrobe(ownerUid: 'user-a');
    expect(items.length, 1);
    expect(items.first['color_family'], 'navy');

    // 2. app_preference per akun tidak tertimpa dan tidak ada baris tanpa owner_uid
    expect(await localDb.preference('gender', ownerUid: 'user-a'), 'female');
    final allPrefs = await db.query('app_preference');
    expect(allPrefs.length, 1);

    // 3. CRUD master data berjalan untuk seluruh keluarga warna & tipe pakaian
    final colors = await localDb.getMasterColors();
    expect(colors.length, greaterThanOrEqualTo(16));

    final newColorId = await localDb.insertMasterColor('terracotta', '#E2725B');
    expect(await localDb.masterColorExists('TERRACOTTA'), isTrue);
    await localDb.updateMasterColor(newColorId, 'terracotta', '#D96B52');
    await localDb.deleteMasterColor(newColorId);
    expect(await localDb.masterColorExists('terracotta'), isFalse);

    final newTypeId = await localDb.insertMasterGarmentType('cardigan', 'outer');
    expect(await localDb.masterGarmentTypeExists('cardigan'), isTrue);
    await localDb.deleteMasterGarmentType(newTypeId);

    await db.close();
  });

  testWidgets('guard rute admin menolak pengguna biasa dan mengizinkan admin', (
    tester,
  ) async {
    final tempDir = Directory.systemTemp.createTempSync('sera_z_admin_test_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => tempDir.path,
        );
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            null,
          );
      if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
    });

    authListenable.setSignedIn(true);

    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: appRouter)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    AdminAccess.debugOverride = false;
    appRouter.go(AppRoutes.admin);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      appRouter.routerDelegate.currentConfiguration.uri.path,
      AppRoutes.home,
    );

    AdminAccess.debugOverride = true;
    appRouter.go(AppRoutes.admin);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      appRouter.routerDelegate.currentConfiguration.uri.path,
      AppRoutes.admin,
    );
  });
}
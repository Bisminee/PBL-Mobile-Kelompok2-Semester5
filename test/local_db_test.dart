import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sera_z/models/garment_labels.dart';
import 'package:sera_z/services/local_db.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Test lapisan data (DAO). Memakai salinan `assets/db/fashion_app.db` yang
/// dibuka dengan konfigurasi dan migrasi yang sama seperti di aplikasi.
void main() {
  sqfliteFfiInit();
  final factory = databaseFactoryFfi;
  const asset = 'assets/db/fashion_app.db';
  const testUid = 'test';

  late Directory folder;
  late Database database;
  late LocalDb dao;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('local_db_test');
    final path = p.join(folder.path, 'fashion_app.db');
    await File(asset).copy(path);
    database = await factory.openDatabase(path, options: LocalDb.openOptions);
    dao = LocalDb.withDatabase(database);
  });

  tearDown(() async {
    await database.close();
    await folder.delete(recursive: true);
  });

  Future<int> tambah({
    String type = 't_shirt',
    String slot = 'top',
    String color = 'black',
    String? colorHex,
    String formality = 'non_formal',
  }) => dao.insertWardrobeItem(
    ownerUid: testUid,
    imagePath: '/foto/$type-$color.jpg',
    type: type,
    slot: slot,
    color: color,
    colorHex: colorHex,
    confidence: 0.9,
    formality: formality,
  );

  Future<bool> adaTabel(Database d, String nama) async => (await d.rawQuery(
    "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
    [nama],
  )).isNotEmpty;

  group('migrasi', () {
    test('database memakai versi 9', () async {
      expect(await database.getVersion(), 9);
    });
  });

  group('lemari', () {
    test('insert lalu wardrobe mengembalikan item urut id naik', () async {
      final a = await tambah();
      final b = await tambah(type: 'pants', slot: 'bottom', color: 'blue');

      final rows = await dao.wardrobe(ownerUid: testUid);

      expect(rows.map((r) => r['id']), [a, b]);
      expect(rows.first['garment_type'], 't_shirt');
      expect(rows.last['slot'], 'bottom');
    });

    test('deleteWardrobeItem menghapus item yang dipilih saja', () async {
      final a = await tambah();
      final b = await tambah(type: 'pants', slot: 'bottom');

      await dao.deleteWardrobeItem(a, ownerUid: testUid);

      final rows = await dao.wardrobe(ownerUid: testUid);
      expect(rows.map((r) => r['id']), [b]);
    });

    test('updateWardrobeItem mengubah atribut tanpa mengganti foto', () async {
      final id = await tambah();
      await dao.updateWardrobeItem(
        ownerUid: testUid,
        id: id,
        type: 'shirt',
        slot: 'top',
        color: 'navy',
        colorHex: '#1A237E',
        formality: 'formal',
        style: 'elegant',
      );

      final row = (await dao.wardrobe(ownerUid: testUid)).single;
      expect(row['garment_type'], 'shirt');
      expect(row['color_family'], 'navy');
      expect(row['color_hex'], '#1A237E');
      expect(row['formality'], 'formal');
      expect(row['style'], 'elegant');
      expect(row['image_path'], '/foto/t_shirt-black.jpg');
    });

    test('warna detektor dipetakan ke warna kanonik saat disimpan', () async {
      await tambah(color: 'beige', colorHex: '#D8C3A5');
      await tambah(
        type: 'pants',
        slot: 'bottom',
        color: 'other',
        colorHex: '#9E9E9E',
      );

      final rows = await dao.wardrobe(ownerUid: testUid);
      expect(rows.map((r) => r['color_family']), ['cream', 'gray']);
    });

    test('insert mengisi audit kelas dan versi classifier', () async {
      final id = await dao.insertWardrobeItem(
        ownerUid: testUid,
        imagePath: '/foto/audit.jpg',
        type: 't_shirt',
        slot: 'top',
        color: 'cream',
        colorHex: '#F2E3C6',
        confidence: 0.9,
        formality: 'non_formal',
        modelClass: 'topwear',
        classifierVersion: 'yolo11n_cls_8',
        colorConfidence: 0.82,
      );

      final row = (await dao.wardrobe(ownerUid: testUid)).single;
      expect(row['id'], id);
      expect(row['model_class'], 'topwear');
      expect(row['classifier_version'], 'yolo11n_cls_8');
      expect(row['color_confidence'], 0.82);

      await tambah(type: 'pants', slot: 'bottom');
      final fallback = (await dao.wardrobe(ownerUid: testUid)).last;
      expect(fallback['model_class'], 'bottomwear');
      expect(fallback['classifier_version'], 'unknown');
    });

    test('update jenis memperbarui model_class', () async {
      final id = await tambah();
      await dao.updateWardrobeItem(
        ownerUid: testUid,
        id: id,
        type: 'pants',
        slot: 'bottom',
        color: 'black',
        colorHex: '#1A1A1A',
        formality: 'non_formal',
      );

      final row = (await dao.wardrobe(ownerUid: testUid)).single;
      expect(row['garment_type'], 'pants');
      expect(row['model_class'], 'bottomwear');
    });

    test('data pakaian dan outfit terpisah per owner_uid', () async {
      Future<int> addFor(String uid, {String type = 't_shirt'}) =>
          dao.insertWardrobeItem(
            ownerUid: uid,
            imagePath: '/foto/$uid-$type.jpg',
            type: type,
            slot: type == 'pants' ? 'bottom' : 'top',
            color: 'black',
            colorHex: '#1A1A1A',
            confidence: 0.9,
            formality: 'non_formal',
          );

      final aTop = await addFor('akun-a');
      final aBottom = await addFor('akun-b', type: 'pants');
      final bTop = await addFor('akun-b');

      expect((await dao.wardrobe(ownerUid: 'akun-a')).length, 1);
      expect((await dao.wardrobe(ownerUid: 'akun-b')).length, 2);

      await dao.saveOutfit('A', 'non_formal', 0.7, [
        aTop,
        aBottom,
      ], ownerUid: 'akun-a');
      await dao.saveOutfit('B', 'non_formal', 0.7, [
        bTop,
        aBottom,
      ], ownerUid: 'akun-b');

      expect((await dao.savedOutfits(ownerUid: 'akun-a')).single.name, 'A');
      expect((await dao.savedOutfits(ownerUid: 'akun-b')).single.name, 'B');

      await dao.deleteUserData('akun-a');
      expect(await dao.wardrobe(ownerUid: 'akun-a'), isEmpty);
      expect((await dao.wardrobe(ownerUid: 'akun-b')).length, 2);
    });

    test('formalitas di luar tiga nilai yang sah ditolak database', () async {
      expect(() => tambah(formality: 'sangat_formal'), throwsException);
    });

    test('label model ditolak foreign key, granularTypeOf lolos', () async {
      // Label model 8 kelas (topwear, bottomwear, ...) tidak ada di
      // ref_garment_type, jadi insert mentah harus gagal.
      expect(() => tambah(type: 'topwear'), throwsException);

      // Pemetaan ke jenis granular harus lolos dan tersimpan sebagai jenis itu.
      await tambah(type: granularTypeOf('topwear')!);
      expect(
        (await dao.wardrobe(ownerUid: testUid)).single['garment_type'],
        't_shirt',
      );
    });
  });

  group('outfit tersimpan', () {
    test('saveOutfit lalu savedOutfits, terbaru lebih dulu', () async {
      final atas = await tambah();
      final bawah1 = await tambah(type: 'pants', slot: 'bottom');
      final bawah2 = await tambah(type: 'shorts', slot: 'bottom');

      await dao.saveOutfit('Pertama', 'non_formal', 0.8, [
        atas,
        bawah1,
      ], ownerUid: testUid);
      await dao.saveOutfit('Kedua', 'formal', 0.6, [
        atas,
        bawah2,
      ], ownerUid: testUid);

      final hasil = await dao.savedOutfits(ownerUid: testUid);
      expect(hasil.map((o) => o.name), ['Kedua', 'Pertama']);
      expect(hasil.first.formality, 'formal');
      expect(hasil.first.score, 0.6);
      expect(
        hasil.first.items.map((g) => g.id),
        containsAll(['$atas', '$bawah2']),
      );
      expect(hasil.last.items.length, 2);
    });

    test('saveOutfit menyimpan slot dan posisi untuk multi-item', () async {
      final atas = await tambah();
      final bawah = await tambah(type: 'pants', slot: 'bottom');
      final sepatu = await tambah(type: 'shoes', slot: 'shoes');

      final id = await dao.saveOutfit('Tiga item', 'non_formal', 0.7, [
        atas,
        bawah,
        sepatu,
      ], ownerUid: testUid);

      final rows = await database.query(
        'outfit_item',
        where: 'outfit_id = ?',
        whereArgs: [id],
        orderBy: 'position ASC',
      );
      expect(rows.map((r) => r['wardrobe_item_id']), [atas, bawah, sepatu]);
      expect(rows.map((r) => r['slot']), ['top', 'bottom', 'shoes']);
      expect(rows.map((r) => r['position']), [0, 1, 2]);

      final saved = (await dao.savedOutfits(ownerUid: testUid)).single;
      expect(saved.items.map((g) => g.id), ['$atas', '$bawah', '$sepatu']);
    });

    test(
      'saveOutfit dua kali dengan item sama tidak membuat duplikat',
      () async {
        final atas = await tambah();
        final bawah = await tambah(type: 'pants', slot: 'bottom');

        final pertama = await dao.saveOutfit('Paduan', 'non_formal', 0.5, [
          atas,
          bawah,
        ], ownerUid: testUid);
        final kedua = await dao.saveOutfit('Paduan lagi', 'formal', 0.7, [
          bawah,
          atas,
        ], ownerUid: testUid);

        expect(kedua, pertama);
        final hasil = await dao.savedOutfits(ownerUid: testUid);
        expect(hasil, hasLength(1));
        expect(hasil.single.name, 'Paduan');
      },
    );

    test('outfitSaved mengenali susunan sama tanpa peduli urutan', () async {
      final atas = await tambah();
      final bawah = await tambah(type: 'pants', slot: 'bottom');
      final lain = await tambah(type: 'skirt', slot: 'bottom');
      await dao.saveOutfit('Paduan', 'non_formal', 0.5, [
        atas,
        bawah,
      ], ownerUid: testUid);

      expect(await dao.outfitSaved([bawah, atas], ownerUid: testUid), isTrue);
      expect(await dao.outfitSaved([atas, lain], ownerUid: testUid), isFalse);
      expect(await dao.outfitSaved([atas], ownerUid: testUid), isFalse);
    });

    test(
      'deleteSavedOutfit hanya menghapus outfit, bukan item lemari',
      () async {
        final atas = await tambah();
        final bawah = await tambah(type: 'pants', slot: 'bottom');
        final id = await dao.saveOutfit('Paduan', 'non_formal', 0.5, [
          atas,
          bawah,
        ], ownerUid: testUid);

        await dao.deleteSavedOutfit(id, ownerUid: testUid);

        expect(await dao.savedOutfits(ownerUid: testUid), isEmpty);
        expect((await dao.wardrobe(ownerUid: testUid)).length, 2);
      },
    );

    test('menghapus item lemari ikut menghapus keterkaitan outfit', () async {
      final atas = await tambah();
      final bawah = await tambah(type: 'pants', slot: 'bottom');
      await dao.saveOutfit('Paduan', 'non_formal', 0.5, [
        atas,
        bawah,
      ], ownerUid: testUid);

      await dao.deleteWardrobeItem(bawah, ownerUid: testUid);

      final hasil = await dao.savedOutfits(ownerUid: testUid);
      expect(hasil.single.items.map((g) => g.id), ['$atas']);
    });
  });

  group('riwayat rekomendasi', () {
    Future<void> catat(int atas, int bawah, {String judul = 'Paduan'}) =>
        dao.logRecommendation(
          ownerUid: testUid,
          topId: atas,
          bottomId: bawah,
          title: judul,
          formality: 'semi_formal',
          score: 0.7,
        );

    test('kosong sebelum ada yang dicatat', () async {
      expect(await dao.recommendationHistory(ownerUid: testUid), isEmpty);
    });

    test(
      'tercatat dengan item, formalitas, dan skor; terbaru lebih dulu',
      () async {
        final atas = await tambah();
        final bawah1 = await tambah(type: 'pants', slot: 'bottom');
        final bawah2 = await tambah(type: 'shorts', slot: 'bottom');

        await catat(atas, bawah1, judul: 'Lama');
        await catat(atas, bawah2, judul: 'Baru');

        final hasil = await dao.recommendationHistory(ownerUid: testUid);
        expect(hasil.map((o) => o.name), ['Baru', 'Lama']);
        expect(hasil.first.formality, 'semi_formal');
        expect(hasil.first.score, 0.7);
        expect(hasil.first.items.map((g) => g.id), ['$atas', '$bawah2']);
      },
    );

    test(
      'logRecommendationItems menyimpan riwayat tiga item berurutan',
      () async {
        final atas = await tambah();
        final bawah = await tambah(type: 'pants', slot: 'bottom');
        final sepatu = await tambah(type: 'shoes', slot: 'shoes');

        await dao.logRecommendationItems(
          ownerUid: testUid,
          itemIds: [atas, bawah, sepatu],
          title: 'Tiga item',
          formality: 'semi_formal',
          score: 0.7,
        );

        final history = (await dao.recommendationHistory(
          ownerUid: testUid,
        )).single;
        expect(history.items.map((g) => g.id), ['$atas', '$bawah', '$sepatu']);

        final child = await database.query(
          'recommendation_history_item',
          orderBy: 'position ASC',
        );
        expect(child.map((r) => r['wardrobe_item_id']), [atas, bawah, sepatu]);
        expect(child.map((r) => r['slot']), ['top', 'bottom', 'shoes']);
        expect(child.map((r) => r['position']), [0, 1, 2]);
      },
    );

    test(
      'pasangan yang sama tidak digandakan dan naik ke paling atas',
      () async {
        final atas = await tambah();
        final bawah1 = await tambah(type: 'pants', slot: 'bottom');
        final bawah2 = await tambah(type: 'shorts', slot: 'bottom');

        await catat(atas, bawah1, judul: 'A');
        await catat(atas, bawah2, judul: 'B');
        await catat(atas, bawah1, judul: 'A');

        final hasil = await dao.recommendationHistory(ownerUid: testUid);
        expect(hasil.map((o) => o.name), ['A', 'B']);
      },
    );

    test('limit membatasi jumlah riwayat', () async {
      final atas = await tambah();
      for (var i = 0; i < 3; i++) {
        final bawah = await tambah(type: 'pants', slot: 'bottom');
        await catat(atas, bawah, judul: 'Paduan $i');
      }

      final hasil = await dao.recommendationHistory(
        ownerUid: testUid,
        limit: 2,
      );
      expect(hasil.map((o) => o.name), ['Paduan 2', 'Paduan 1']);
    });

    test('riwayat ikut hilang saat item lemari dihapus', () async {
      final atas = await tambah();
      final bawah = await tambah(type: 'pants', slot: 'bottom');
      await catat(atas, bawah);

      await dao.deleteWardrobeItem(atas, ownerUid: testUid);

      expect(await dao.recommendationHistory(ownerUid: testUid), isEmpty);
    });

    test('riwayat tetap ada setelah database dibuka ulang', () async {
      final atas = await tambah();
      final bawah = await tambah(type: 'pants', slot: 'bottom');
      await catat(atas, bawah);
      final path = database.path;
      await database.close();

      database = await factory.openDatabase(path, options: LocalDb.openOptions);
      dao = LocalDb.withDatabase(database);

      expect((await dao.recommendationHistory(ownerUid: testUid)).length, 1);
    });
  });

  group('preferensi', () {
    test('null bila belum diatur, lalu nilai terakhir yang berlaku', () async {
      expect(await dao.preference('notifikasi', ownerUid: testUid), isNull);

      await dao.setPreference('notifikasi', 'on', ownerUid: testUid);
      await dao.setPreference('notifikasi', 'off', ownerUid: testUid);

      expect(await dao.preference('notifikasi', ownerUid: testUid), 'off');
    });
  });

  group('lookup ML', () {
    test(
      'predictFormality memakai nilai awal bila kombinasi tidak ada',
      () async {
        final r = await dao.predictFormality(
          'tidak_ada',
          'tidak_ada',
          'male',
          'adult',
        );

        expect(r['pred'], 'non_formal');
        expect(r['p_non_formal'], 1.0);
      },
    );

    test('predictFormality dan predictStyles membaca tabel asset', () async {
      final baris = (await database.rawQuery(
        'SELECT garment_type, color_family, gender, age_group, pred '
        'FROM ml_formality LIMIT 1',
      )).single;
      final args = [
        baris['garment_type'] as String,
        baris['color_family'] as String,
        baris['gender'] as String,
        baris['age_group'] as String,
      ];

      final formalitas = await dao.predictFormality(
        args[0],
        args[1],
        args[2],
        args[3],
      );
      final gaya = await dao.predictStyles(args[0], args[1], args[2], args[3]);

      expect(formalitas['pred'], baris['pred']);
      expect(gaya, isNotEmpty);
      final prob = gaya.map((r) => r['prob'] as double).toList();
      expect(prob, [...prob]..sort((a, b) => b.compareTo(a)));
    });

    test('warna kanonik memakai ml_family untuk lookup ML', () async {
      final baris = (await database.rawQuery(
        'SELECT garment_type, gender, age_group, pred FROM ml_formality '
        "WHERE color_family = 'beige' LIMIT 1",
      )).single;
      final args = [
        baris['garment_type'] as String,
        'cream',
        baris['gender'] as String,
        baris['age_group'] as String,
      ];

      final formalitas = await dao.predictFormality(
        args[0],
        args[1],
        args[2],
        args[3],
      );
      final gaya = await dao.predictStyles(args[0], args[1], args[2], args[3]);

      expect(formalitas['pred'], baris['pred']);
      expect(gaya, isNotEmpty);
    });

    test('recommendForSlot memakai ml_family untuk warna kanonik', () async {
      final id = await tambah(color: 'cream');

      final hasil = await dao.recommendForSlot(
        selectedIds: [id],
        slot: 'bottom',
        formality: 'non_formal',
        gender: 'unisex',
        age: 'adult',
      );

      expect(hasil, isNotEmpty);
    });

    test('recommendForSlot kosong bila belum ada item terpilih', () async {
      final r = await dao.recommendForSlot(
        selectedIds: const [],
        slot: 'shoes',
        formality: 'non_formal',
        gender: 'unisex',
        age: 'adult',
      );

      expect(r, isEmpty);
    });
  });

  group('migrasi skema', () {
    test('database asset baru langsung punya tabel baru', () async {
      expect(await adaTabel(database, 'app_preference'), isTrue);
      expect(await adaTabel(database, 'recommendation_history'), isTrue);
      expect(await adaTabel(database, 'recommendation_history_item'), isTrue);
      expect(await adaTabel(database, 'ref_model_class'), isTrue);
    });

    test('v9 menambah metadata outfit dan riwayat item', () async {
      final outfitColumns = await database.rawQuery(
        'PRAGMA table_info(outfit_item)',
      );
      expect(
        outfitColumns.map((c) => c['name']),
        containsAll(['slot', 'position']),
      );
      final historyColumns = await database.rawQuery(
        'PRAGMA table_info(recommendation_history_item)',
      );
      expect(
        historyColumns.map((c) => c['name']),
        containsAll(['history_id', 'wardrobe_item_id', 'slot', 'position']),
      );
    });

    test('v8 mengisi referensi 8 kelas dan 17 warna aktif', () async {
      final classes = await database.query('ref_model_class');
      expect(classes, hasLength(8));
      expect(
        classes.singleWhere((r) => r['model_class'] == 'other')['is_garment'],
        0,
      );

      final active = await database.query('ref_color', where: 'is_active = 1');
      expect(active, hasLength(17));
      expect(
        active.map((r) => r['color_family']),
        containsAll([
          'black',
          'white',
          'gray',
          'cream',
          'brown',
          'red',
          'maroon',
          'pink',
          'orange',
          'yellow',
          'green',
          'olive',
          'teal',
          'blue',
          'navy',
          'purple',
          'multicolor',
        ]),
      );
      final cream = active.singleWhere((r) => r['color_family'] == 'cream');
      expect(cream['ml_family'], 'beige');

      final aliases = await database.query(
        'ref_color',
        where: 'color_family IN (?, ?)',
        whereArgs: ['beige', 'other'],
      );
      expect(aliases, hasLength(2));
      expect(aliases.every((r) => r['is_active'] == 0), isTrue);

      final types = await database.query('ref_garment_type');
      expect(types, hasLength(19));
      expect(types.every((r) => r['model_class'] != null), isTrue);
      expect(
        types.singleWhere((r) => r['garment_type'] == 't_shirt')['model_class'],
        'topwear',
      );
      expect(
        types.singleWhere((r) => r['garment_type'] == 'pants')['model_class'],
        'bottomwear',
      );
    });

    test('v8 mempertahankan item lama dan memetakan warna alias', () async {
      final path = p.join(folder.path, 'lama-v8.db');
      await File(asset).copy(path);
      final lama = await factory.openDatabase(
        path,
        options: OpenDatabaseOptions(version: 1, onCreate: (d, _) async {}),
      );
      final topId = await lama.insert('wardrobe_item', {
        'image_path': '/foto/atas.jpg',
        'garment_type': 't_shirt',
        'slot': 'top',
        'color_family': 'beige',
        'detection_conf': 0.9,
        'formality': 'non_formal',
      });
      final bottomId = await lama.insert('wardrobe_item', {
        'image_path': '/foto/bawah.jpg',
        'garment_type': 'pants',
        'slot': 'bottom',
        'color_family': 'other',
        'detection_conf': 0.8,
        'formality': 'non_formal',
      });
      await lama.close();

      final baru = await factory.openDatabase(
        path,
        options: LocalDb.openOptions,
      );
      addTearDown(baru.close);

      final rows = await baru.query('wardrobe_item', orderBy: 'id ASC');
      expect(rows.map((r) => r['id']), [topId, bottomId]);
      expect(rows.map((r) => r['color_family']), ['cream', 'gray']);
      expect(rows.map((r) => r['model_class']), ['topwear', 'bottomwear']);
      expect(rows.every((r) => r['classifier_version'] == 'legacy'), isTrue);
      expect(await baru.getVersion(), 9);
      expect(await baru.rawQuery('PRAGMA foreign_key_check'), isEmpty);
    });

    test('versi 2 ditingkatkan tanpa menghilangkan data lama', () async {
      final path = p.join(folder.path, 'lama.db');
      await File(asset).copy(path);
      final lama = await factory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 2,
          onCreate: (d, _) => d.execute(
            'CREATE TABLE app_preference ('
            'key TEXT PRIMARY KEY, value TEXT NOT NULL)',
          ),
        ),
      );
      await lama.insert('app_preference', {'key': 'k', 'value': 'v'});
      expect(await adaTabel(lama, 'recommendation_history'), isFalse);
      await lama.close();

      final baru = await factory.openDatabase(
        path,
        options: LocalDb.openOptions,
      );
      addTearDown(baru.close);

      expect(await adaTabel(baru, 'recommendation_history'), isTrue);
      expect(
        await LocalDb.withDatabase(
          baru,
        ).preference('k', ownerUid: '__legacy__'),
        'v',
      );
    });
  });
}

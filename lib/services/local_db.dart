// SQLite: menyimpan data user (wardrobe_item, outfit) dan membaca tabel hasil ML
// (ml_formality, ml_style, ml_pair_score, catalog_item) dari fashion_app.db.
// Asset: assets/db/fashion_app.db (didaftarkan di pubspec.yaml).
import 'dart:io';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/garment.dart';
import '../models/saved_outfit.dart';

class LocalDb {
  LocalDb._();
  static final LocalDb instance = LocalDb._();

  /// Memakai database yang sudah terbuka, mis. database sementara pada test.
  @visibleForTesting
  LocalDb.withDatabase(Database database) : _opening = Future.value(database);

  static const _assetPath = 'assets/db/fashion_app.db';

  // Asset hanya disalin SEKALI, saat file belum ada di perangkat. Bila fashion_app.db di asset
  // diganti (model baru), uninstall aplikasi dulu. Wardrobe user ikut hilang karena satu file.
  // Untuk rilis, pisahkan data user dan tabel ML menjadi dua file DB.
  // Versi 2 menambah tabel app_preference untuk pengaturan lokal profil.
  // Versi 3 menambah tabel recommendation_history untuk riwayat rekomendasi.
  // Versi 4 menambah lima warna baru ke ref_color agar edit atribut bisa
  // memakai 16 keluarga warna.
  // Versi 5 memisahkan data pengguna per akun dengan owner_uid.
  // Versi 6 menambah tabel master data (ref_garment_type, ref_color, app_meta)
  // untuk pengelolaan Admin Master Data (E8.6).
  // Catatan: versi 1 adalah skema di assets/db/fashion_app.db.
  static const _version = 6;

  // Satu Future dipakai bersama: pemanggil pertama (preload engine dan WardrobeNotifier jalan
  // hampir bersamaan) tidak boleh sama-sama menyalin file asset.
  Future<Database>? _opening;

  Future<Database> get db => _opening ??= _open();

  Future<Database> _open() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'fashion_app.db');
    if (!await File(path).exists()) {
      final data = await rootBundle.load(_assetPath);
      await File(path).writeAsBytes(data.buffer.asUint8List(), flush: true);
    }
    return openDatabase(
      path,
      version: openOptions.version,
      onConfigure: openOptions.onConfigure,
      onCreate: openOptions.onCreate,
      onUpgrade: openOptions.onUpgrade,
      onOpen: openOptions.onOpen,
    );
  }

  /// Konfigurasi pembukaan database. Dipisah agar test memakai migrasi yang sama.
  ///
  /// Database dari asset sudah berisi skema versi 1. Tabel baru ditambahkan
  /// lewat onUpgrade (pengguna lama) atau onCreate (pemasangan baru, karena
  /// user_version di asset masih 0).
  @visibleForTesting
  static final OpenDatabaseOptions openOptions = OpenDatabaseOptions(
    version: _version,
    // Foreign key dimatikan saat migrasi agar tabel referensi bisa dibangun
    // ulang tanpa melanggar relasi wardrobe_item. Diaktifkan lagi lewat onOpen.
    onConfigure: (d) => d.execute('PRAGMA foreign_keys = OFF'),
    onCreate: (d, versi) => _buatTabelBaru(d, 0, versi),
    onUpgrade: _buatTabelBaru,
    onOpen: (d) => d.execute('PRAGMA foreign_keys = ON'),
  );

  static Future<void> _buatTabelBaru(
    Database d,
    int versiLama,
    int versiBaru,
  ) async {
    if (versiLama < 2) {
      await d.execute(
        'CREATE TABLE IF NOT EXISTS app_preference ('
        'key TEXT PRIMARY KEY, value TEXT NOT NULL)',
      );
    }
    if (versiLama < 3) {
      // Satu baris per pasangan atasan-bawahan; dilihat lagi berarti baris baru
      // menggantikan yang lama sehingga urutan id menunjukkan yang terbaru.
      await d.execute(
        'CREATE TABLE IF NOT EXISTS recommendation_history ('
        'id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'top_item_id INTEGER NOT NULL REFERENCES wardrobe_item(id) ON DELETE CASCADE, '
        'bottom_item_id INTEGER NOT NULL REFERENCES wardrobe_item(id) ON DELETE CASCADE, '
        'title TEXT NOT NULL, '
        'target_formality TEXT NOT NULL, '
        'match_score REAL, '
        "created_at TEXT NOT NULL DEFAULT (datetime('now')), "
        'UNIQUE (top_item_id, bottom_item_id))',
      );
    }
    if (versiLama < 4) {
      const colors = {
        'cream': '#F2E3C6',
        'maroon': '#7B1F2B',
        'olive': '#6B8E23',
        'teal': '#00897B',
        'navy': '#1A237E',
      };
      for (final entry in colors.entries) {
        await d.insert('ref_color', {
          'color_family': entry.key,
          'hex': entry.value,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
    }
    if (versiLama < 5) {
      for (final table in [
        'wardrobe_item',
        'outfit',
        'recommendation_history',
      ]) {
        final columns = await d.rawQuery('PRAGMA table_info($table)');
        final hasOwner = columns.any((c) => c['name'] == 'owner_uid');
        if (!hasOwner) {
          await d.execute('ALTER TABLE $table ADD COLUMN owner_uid TEXT');
        }
        await d.execute(
          "UPDATE $table SET owner_uid = '__legacy__' "
          'WHERE owner_uid IS NULL OR owner_uid = \'\'',
        );
      }

      // app_preference lama memakai key sebagai primary key. Tabel baru
      // memakai pasangan (owner_uid, key) agar preferensi tidak tercampur.
      await d.execute(
        'CREATE TABLE IF NOT EXISTS app_preference_v5 ('
        'owner_uid TEXT NOT NULL, '
        'key TEXT NOT NULL, '
        'value TEXT NOT NULL, '
        'PRIMARY KEY (owner_uid, key))',
      );
      final prefs = await d.query('app_preference');
      for (final row in prefs) {
        await d.insert('app_preference_v5', {
          'owner_uid': '__legacy__',
          'key': row['key'],
          'value': row['value'],
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
      await d.execute('DROP TABLE app_preference');
      await d.execute('ALTER TABLE app_preference_v5 RENAME TO app_preference');

      await d.execute(
        'CREATE INDEX IF NOT EXISTS idx_wardrobe_owner '
        'ON wardrobe_item(owner_uid)',
      );
      await d.execute(
        'CREATE INDEX IF NOT EXISTS idx_outfit_owner ON outfit(owner_uid)',
      );
      await d.execute(
        'CREATE INDEX IF NOT EXISTS idx_history_owner '
        'ON recommendation_history(owner_uid)',
      );
    }
    if (versiLama < 6) {
      await _createMasterTables(d);
    }
  }

  /// Membuat dan menyelaraskan tabel master data (versi 6) tanpa menghapus
  /// data referensi yang sudah ada maupun menyentuh app_preference per akun.
  static Future<void> _createMasterTables(Database d) async {
    // Rename tabel referensi tidak boleh menulis ulang foreign key di tabel
    // lain saat migrasi. Foreign key sendiri dimatikan lewat onConfigure.
    await d.execute('PRAGMA legacy_alter_table = ON');
    try {
      await d.execute(
        'CREATE TABLE IF NOT EXISTS app_meta ('
        'key TEXT PRIMARY KEY, value TEXT NOT NULL)',
      );

      final typeCols = await d.rawQuery(
        'PRAGMA table_info(ref_garment_type)',
      );
      final hasTypeName = typeCols.any((c) => c['name'] == 'name');
      final hasGarmentType = typeCols.any((c) => c['name'] == 'garment_type');
      final hasSlot = typeCols.any((c) => c['name'] == 'slot');

      if (typeCols.isNotEmpty && !hasTypeName) {
        // Tabel ref_garment_type bawaan aset memakai garment_type sebagai
        // primary key, bukan id + name. Migrasikan tanpa menghapus isinya.
        await d.execute(
          'ALTER TABLE ref_garment_type RENAME TO _old_ref_garment_type',
        );
        await d.execute(
          'CREATE TABLE ref_garment_type ('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'name TEXT NOT NULL, '
          'garment_type TEXT UNIQUE, '
          'slot TEXT NOT NULL)',
        );
        if (hasGarmentType && hasSlot) {
          await d.execute(
            'INSERT INTO ref_garment_type (name, garment_type, slot) '
            'SELECT garment_type, garment_type, slot FROM _old_ref_garment_type',
          );
        }
        await d.execute('DROP TABLE _old_ref_garment_type');
      } else {
        await d.execute(
          'CREATE TABLE IF NOT EXISTS ref_garment_type ('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'name TEXT NOT NULL, '
          'garment_type TEXT UNIQUE, '
          'slot TEXT NOT NULL)',
        );
        if (typeCols.isNotEmpty && !hasGarmentType) {
          // Selaraskan tabel lama yang sudah memakai name tetapi belum punya
          // kolom garment_type.
          await d.execute(
            'ALTER TABLE ref_garment_type ADD COLUMN garment_type TEXT',
          );
          await d.execute(
            'UPDATE ref_garment_type SET garment_type = name '
            'WHERE garment_type IS NULL',
          );
        }
      }

      final colorCols = await d.rawQuery('PRAGMA table_info(ref_color)');
      if (colorCols.isEmpty) {
        await d.execute(
          'CREATE TABLE ref_color ('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'color_family TEXT NOT NULL UNIQUE, hex TEXT)',
        );
      } else if (!colorCols.any((c) => c['name'] == 'id')) {
        // Tabel ref_color bawaan aset memiliki kolom (color_family, hex) tanpa id.
        // Migrasikan ke skema ber-id sambil mempertahankan seluruh 16 warna.
        final hexCol = colorCols.any((c) => c['name'] == 'hex')
            ? 'hex'
            : (colorCols.any((c) => c['name'] == 'hex_code')
                  ? 'hex_code'
                  : null);
        await d.execute(
          'CREATE TABLE ref_color_v6 ('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'color_family TEXT NOT NULL UNIQUE, hex TEXT)',
        );
        if (hexCol != null) {
          await d.execute(
            'INSERT OR IGNORE INTO ref_color_v6 (color_family, hex) '
            'SELECT color_family, $hexCol FROM ref_color',
          );
        } else {
          await d.execute(
            'INSERT OR IGNORE INTO ref_color_v6 (color_family) '
            'SELECT color_family FROM ref_color',
          );
        }
        await d.execute('DROP TABLE ref_color');
        await d.execute('ALTER TABLE ref_color_v6 RENAME TO ref_color');
      } else if (!colorCols.any((c) => c['name'] == 'hex')) {
        await d.execute('ALTER TABLE ref_color ADD COLUMN hex TEXT');
        if (colorCols.any((c) => c['name'] == 'hex_code')) {
          await d.execute(
            'UPDATE ref_color SET hex = hex_code WHERE hex IS NULL',
          );
        }
      }
    } finally {
      await d.execute('PRAGMA legacy_alter_table = OFF');
    }
  }

  // ---------- Lookup ML (hasil model sklearn yang sudah dihitung untuk semua kombinasi) ----------

  /// Prediksi formalitas: non_formal | semi_formal | formal beserta probabilitasnya.
  Future<Map<String, dynamic>> predictFormality(
    String type,
    String color,
    String gender,
    String age,
  ) async {
    final d = await db;
    final r = await d.rawQuery(
      'SELECT pred, p_non_formal, p_semi_formal, p_formal FROM ml_formality '
      'WHERE garment_type=? AND color_family=? AND gender=? AND age_group=?',
      [type, color, gender, age],
    );
    if (r.isEmpty) {
      return {
        'pred': 'non_formal',
        'p_non_formal': 1.0,
        'p_semi_formal': 0.0,
        'p_formal': 0.0,
      };
    }
    return r.first;
  }

  /// Top-3 style (casual, minimalist, ...) beserta probabilitas, terurut menurun.
  Future<List<Map<String, dynamic>>> predictStyles(
    String type,
    String color,
    String gender,
    String age,
  ) async {
    final d = await db;
    return d.rawQuery(
      'SELECT style, prob FROM ml_style '
      'WHERE garment_type=? AND color_family=? AND gender=? AND age_group=? ORDER BY prob DESC',
      [type, color, gender, age],
    );
  }

  // ---------- Data user ----------

  Future<int> insertWardrobeItem({
    required String ownerUid,
    required String imagePath,
    required String type,
    required String slot,
    required String color,
    String? colorHex,
    required double confidence,
    required String formality,
    String? style,
  }) async {
    final d = await db;
    return d.insert('wardrobe_item', {
      'owner_uid': ownerUid,
      'image_path': imagePath,
      'garment_type': type,
      'slot': slot,
      'color_family': color,
      'color_hex': colorHex,
      'detection_conf': confidence,
      'formality': formality,
      'style': style,
    });
  }

  /// Memperbarui atribut pakaian tanpa mengubah foto dan tanggal ditambahkan.
  Future<void> updateWardrobeItem({
    required int id,
    required String ownerUid,
    required String type,
    required String slot,
    required String color,
    required String colorHex,
    required String formality,
    String? style,
  }) async {
    final d = await db;
    await d.update(
      'wardrobe_item',
      {
        'garment_type': type,
        'slot': slot,
        'color_family': color,
        'color_hex': colorHex,
        'formality': formality,
        'style': style,
      },
      where: 'id = ? AND owner_uid = ?',
      whereArgs: [id, ownerUid],
    );
  }

  /// Urut id naik: item terbaru ada di akhir daftar (sesuai WardrobeNotifier.latest).
  Future<List<Map<String, dynamic>>> wardrobe({
    required String ownerUid,
  }) async => (await db).query(
    'wardrobe_item',
    where: 'owner_uid = ?',
    whereArgs: [ownerUid],
    orderBy: 'id ASC',
  );

  Future<void> deleteWardrobeItem(int id, {required String ownerUid}) async =>
      (await db).delete(
        'wardrobe_item',
        where: 'id = ? AND owner_uid = ?',
        whereArgs: [id, ownerUid],
      );

  Future<int> saveOutfit(
    String name,
    String formality,
    double score,
    List<int> itemIds, {
    required String ownerUid,
  }) async {
    final d = await db;
    return d.transaction((t) async {
      final id = await t.insert('outfit', {
        'owner_uid': ownerUid,
        'name': name,
        'target_formality': formality,
        'match_score': score,
      });
      for (final w in itemIds) {
        await t.insert('outfit_item', {'outfit_id': id, 'wardrobe_item_id': w});
      }
      return id;
    });
  }

  /// True bila sudah ada outfit tersimpan dengan susunan item yang sama.
  /// Dipakai agar tombol "Simpan Outfit" tidak membuat duplikat.
  Future<bool> outfitSaved(
    List<int> itemIds, {
    required String ownerUid,
  }) async {
    if (itemIds.length < 2) return false;
    final d = await db;
    final rows = await d.rawQuery(
      'SELECT oi.outfit_id, oi.wardrobe_item_id '
      'FROM outfit_item oi JOIN outfit o ON o.id = oi.outfit_id '
      'WHERE o.owner_uid = ?',
      [ownerUid],
    );
    final perOutfit = <int, Set<int>>{};
    for (final r in rows) {
      perOutfit
          .putIfAbsent(r['outfit_id'] as int, () => <int>{})
          .add(r['wardrobe_item_id'] as int);
    }
    final target = itemIds.toSet();
    return perOutfit.values.any(
      (s) => s.length == target.length && s.containsAll(target),
    );
  }

  /// Mengubah nama dan formalitas outfit tersimpan tanpa mengubah itemnya.
  Future<void> updateSavedOutfit(
    int id, {
    required String ownerUid,
    required String name,
    required String formality,
  }) async {
    final d = await db;
    await d.update(
      'outfit',
      {'name': name.trim(), 'target_formality': formality},
      where: 'id = ? AND owner_uid = ?',
      whereArgs: [id, ownerUid],
    );
  }

  /// Menghapus satu outfit tersimpan. Item lemari tidak ikut dihapus.
  Future<void> deleteSavedOutfit(int id, {required String ownerUid}) async {
    final d = await db;
    await d.transaction((t) async {
      final owned = await t.query(
        'outfit',
        columns: ['id'],
        where: 'id = ? AND owner_uid = ?',
        whereArgs: [id, ownerUid],
        limit: 1,
      );
      if (owned.isEmpty) return;
      await t.delete('outfit_item', where: 'outfit_id = ?', whereArgs: [id]);
      await t.delete(
        'outfit',
        where: 'id = ? AND owner_uid = ?',
        whereArgs: [id, ownerUid],
      );
    });
  }

  /// Semua outfit tersimpan, terbaru lebih dulu, beserta item lemari di dalamnya.
  Future<List<SavedOutfit>> savedOutfits({required String ownerUid}) async {
    final d = await db;
    final outfits = await d.query(
      'outfit',
      where: 'owner_uid = ?',
      whereArgs: [ownerUid],
      orderBy: 'id DESC',
    );
    if (outfits.isEmpty) return <SavedOutfit>[];

    final rows = await d.rawQuery(
      'SELECT oi.outfit_id, w.* FROM outfit_item oi '
      'JOIN outfit o ON o.id = oi.outfit_id '
      'JOIN wardrobe_item w ON w.id = oi.wardrobe_item_id '
      'WHERE o.owner_uid = ? '
      'ORDER BY oi.outfit_id DESC',
      [ownerUid],
    );
    final itemsPerOutfit = <int, List<Garment>>{};
    for (final row in rows) {
      final id = row['outfit_id'] as int;
      itemsPerOutfit
          .putIfAbsent(id, () => <Garment>[])
          .add(Garment.fromRow(row));
    }

    return [
      for (final o in outfits)
        SavedOutfit(
          id: o['id'] as int,
          name: o['name'] as String,
          formality: o['target_formality'] as String,
          score: (o['match_score'] as num?)?.toDouble() ?? 0,
          createdAt:
              DateTime.tryParse((o['created_at'] as String?) ?? '') ??
              DateTime.now(),
          items: itemsPerOutfit[o['id']] ?? const <Garment>[],
        ),
    ];
  }

  // ---------- Riwayat rekomendasi ----------

  /// Mencatat bahwa pengguna melihat rekomendasi atasan + bawahan ini.
  /// Pasangan yang sama tidak digandakan; catatan lama diganti yang terbaru.
  Future<void> logRecommendation({
    required String ownerUid,
    required int topId,
    required int bottomId,
    required String title,
    required String formality,
    required double score,
  }) async {
    final d = await db;
    await d.insert('recommendation_history', {
      'owner_uid': ownerUid,
      'top_item_id': topId,
      'bottom_item_id': bottomId,
      'title': title,
      'target_formality': formality,
      'match_score': score,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Riwayat rekomendasi, terbaru lebih dulu. Item yang sudah dihapus dari
  /// lemari ikut hilang dari riwayat.
  Future<List<SavedOutfit>> recommendationHistory({
    required String ownerUid,
    int limit = 50,
  }) async {
    final d = await db;
    final rows = await d.query(
      'recommendation_history',
      where: 'owner_uid = ?',
      whereArgs: [ownerUid],
      orderBy: 'id DESC',
      limit: limit,
    );
    if (rows.isEmpty) return <SavedOutfit>[];

    final ids = {
      for (final r in rows) ...[
        r['top_item_id'] as int,
        r['bottom_item_id'] as int,
      ],
    }.toList();
    final items = await d.query(
      'wardrobe_item',
      where:
          'owner_uid = ? AND id IN (${List.filled(ids.length, '?').join(',')})',
      whereArgs: [ownerUid, ...ids],
    );
    final byId = {for (final r in items) r['id'] as int: Garment.fromRow(r)};

    return [
      for (final r in rows)
        SavedOutfit(
          id: r['id'] as int,
          name: r['title'] as String,
          formality: r['target_formality'] as String,
          score: (r['match_score'] as num?)?.toDouble() ?? 0,
          createdAt:
              DateTime.tryParse((r['created_at'] as String?) ?? '') ??
              DateTime.now(),
          items: [
            byId[r['top_item_id']],
            byId[r['bottom_item_id']],
          ].whereType<Garment>().toList(),
        ),
    ];
  }

  // ---------- Pengaturan lokal (mis. preferensi notifikasi) ----------

  Future<String?> preference(String key, {required String ownerUid}) async {
    final d = await db;
    final rows = await d.query(
      'app_preference',
      where: 'owner_uid = ? AND key = ?',
      whereArgs: [ownerUid, key],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['value'] as String?;
  }

  Future<void> setPreference(
    String key,
    String value, {
    required String ownerUid,
  }) async {
    final d = await db;
    await d.insert('app_preference', {
      'owner_uid': ownerUid,
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Jumlah data lama yang belum memiliki pemilik akun.
  Future<int> legacyDataCount() async {
    final d = await db;
    final rows = await d.rawQuery(
      "SELECT "
      "(SELECT COUNT(*) FROM wardrobe_item WHERE owner_uid = '__legacy__') + "
      "(SELECT COUNT(*) FROM outfit WHERE owner_uid = '__legacy__') + "
      "(SELECT COUNT(*) FROM recommendation_history WHERE owner_uid = '__legacy__') + "
      "(SELECT COUNT(*) FROM app_preference WHERE owner_uid = '__legacy__') "
      'AS n',
    );
    return (rows.first['n'] as num?)?.toInt() ?? 0;
  }

  /// Item lama yang belum memiliki pemilik akun.
  Future<List<Map<String, dynamic>>> legacyWardrobe() async => (await db).query(
    'wardrobe_item',
    where: "owner_uid = '__legacy__'",
    orderBy: 'id ASC',
  );

  /// Memindahkan satu item lama ke akun dan memperbarui path fotonya.
  Future<void> claimLegacyWardrobeItem(
    int id, {
    required String ownerUid,
    required String imagePath,
  }) async {
    final d = await db;
    await d.update(
      'wardrobe_item',
      {'owner_uid': ownerUid, 'image_path': imagePath},
      where: "id = ? AND owner_uid = '__legacy__'",
      whereArgs: [id],
    );
  }

  /// Memindahkan seluruh data lama ke akun yang sedang login.
  Future<void> claimLegacyData(String ownerUid) async {
    final d = await db;
    await d.transaction((t) async {
      for (final table in [
        'wardrobe_item',
        'outfit',
        'recommendation_history',
        'app_preference',
      ]) {
        await t.update(table, {
          'owner_uid': ownerUid,
        }, where: "owner_uid = '__legacy__'");
      }
    });
  }

  /// Menghapus seluruh data milik satu akun. Tabel referensi dan ML tidak disentuh.
  Future<void> deleteUserData(String ownerUid) async {
    final d = await db;
    await d.transaction((t) async {
      final outfits = await t.query(
        'outfit',
        columns: ['id'],
        where: 'owner_uid = ?',
        whereArgs: [ownerUid],
      );
      for (final row in outfits) {
        await t.delete(
          'outfit_item',
          where: 'outfit_id = ?',
          whereArgs: [row['id']],
        );
      }
      await t.delete('outfit', where: 'owner_uid = ?', whereArgs: [ownerUid]);
      await t.delete(
        'recommendation_history',
        where: 'owner_uid = ?',
        whereArgs: [ownerUid],
      );
      await t.delete(
        'wardrobe_item',
        where: 'owner_uid = ?',
        whereArgs: [ownerUid],
      );
      await t.delete(
        'app_preference',
        where: 'owner_uid = ?',
        whereArgs: [ownerUid],
      );
    });
  }

  /// Saran item untuk satu slot yang belum ada, diurut rata-rata skor pasangan terhadap item terpilih.
  /// Gender 'unisex' berarti tidak memfilter gender; selain itu katalog pria/wanita + unisex.
  Future<List<Map<String, dynamic>>> recommendForSlot({
    required List<int> selectedIds,
    required String slot,
    required String formality,
    required String gender,
    required String age,
    int k = 3,
  }) async {
    if (selectedIds.isEmpty) return [];
    final d = await db;
    final ph = List.filled(selectedIds.length, '?').join(',');
    final filterGender = gender != 'unisex';
    return d.rawQuery(
      '''
      SELECT c.garment_type, c.color_family, AVG(p.score) AS score
      FROM catalog_item c
      JOIN wardrobe_item w ON w.id IN ($ph)
      JOIN ml_pair_score p ON p.type_a=w.garment_type AND p.color_a=w.color_family
                          AND p.type_b=c.garment_type AND p.color_b=c.color_family
      WHERE c.slot=? AND c.formality=? ${filterGender ? "AND c.gender IN (?, 'unisex')" : ''} AND c.age_group=?
      GROUP BY c.garment_type, c.color_family ORDER BY score DESC LIMIT ?''',
      [...selectedIds, slot, formality, if (filterGender) gender, age, k],
    );
  }

  // ---------- Master data / Admin (E8.6) ----------
  // Tabel referensi ref_garment_type dan ref_color yang dikelola lewat halaman Admin.

  // Penanda di tabel global app_meta bahwa master data sudah pernah diisi awal.
  // Dipisah dari app_preference (per akun) agar tidak menimpa owner_uid.
  static const _seedKey = 'master_seeded';

  // Kode warna bawaan untuk 16 keluarga warna (termasuk cream, maroon, olive, teal, navy).
  static const _defaultHex = <String, String>{
    'black': '#000000',
    'white': '#FFFFFF',
    'gray': '#808080',
    'grey': '#808080',
    'beige': '#F5F5DC',
    'cream': '#F2E3C6',
    'brown': '#8B4513',
    'red': '#D32F2F',
    'maroon': '#7B1F2B',
    'orange': '#F57C00',
    'yellow': '#FBC02D',
    'green': '#388E3C',
    'olive': '#6B8E23',
    'teal': '#00897B',
    'blue': '#1976D2',
    'navy': '#1A237E',
    'purple': '#7B1FA2',
    'pink': '#EC407A',
  };

  // Cadangan bila catalog_item kosong atau tidak terbaca.
  // Urutan 9 kelas sama dengan urutan training model.
  static const _fallbackTypes = <String, String>{
    'dress': 'dress',
    'long_pants': 'bottom',
    'long_sleeve': 'top',
    'outerwear': 'outer',
    'shirt': 'top',
    'shoes': 'shoes',
    'shorts': 'bottom',
    'skirt': 'bottom',
    'tshirt': 'top',
  };

  /// Mengisi master data awal SATU KALI. Tidak menyalin ulang bila ref_garment_type
  /// atau ref_color sudah terisi dan tidak menyentuh app_preference akun pengguna.
  Future<void> ensureMasterSeeded() async {
    final d = await db;
    final done = await d.query(
      'app_meta',
      where: 'key = ?',
      whereArgs: [_seedKey],
      limit: 1,
    );
    if (done.isNotEmpty) return;

    var types = <Map<String, dynamic>>[];
    var colors = <Map<String, dynamic>>[];
    try {
      types = await d.rawQuery(
        'SELECT DISTINCT garment_type AS name, slot FROM catalog_item '
        'ORDER BY garment_type',
      );
      colors = await d.rawQuery(
        'SELECT DISTINCT color_family FROM catalog_item ORDER BY color_family',
      );
    } catch (_) {
      // lanjut ke data cadangan
    }

    final typeRows = types.isNotEmpty
        ? [
            for (final t in types)
              {
                'name': t['name'] as String,
                'garment_type': t['name'] as String,
                'slot': t['slot'] as String,
              },
          ]
        : [
            for (final e in _fallbackTypes.entries)
              {
                'name': e.key,
                'garment_type': e.key,
                'slot': e.value,
              },
          ];

    final colorNames = <String>{
      for (final c in colors) c['color_family'] as String,
      ..._defaultHex.keys.where((k) => k != 'grey'),
    }.toList();

    await d.transaction((t) async {
      final nType =
          Sqflite.firstIntValue(
            await t.rawQuery('SELECT COUNT(*) FROM ref_garment_type'),
          ) ??
          0;
      if (nType == 0) {
        for (final r in typeRows) {
          await t.insert('ref_garment_type', r);
        }
      }
      final nColor =
          Sqflite.firstIntValue(
            await t.rawQuery('SELECT COUNT(*) FROM ref_color'),
          ) ??
          0;
      if (nColor == 0) {
        for (final name in colorNames) {
          await t.insert('ref_color', {
            'color_family': name,
            'hex': _defaultHex[name.toLowerCase()],
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
        }
      }
      await t.insert('app_meta', {
        'key': _seedKey,
        'value': '1',
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }

  // -- Tipe pakaian (ref_garment_type) --

  /// Semua tipe pakaian, urut nama.
  Future<List<Map<String, dynamic>>> getMasterGarmentTypes() async {
    final d = await db;
    return d.query('ref_garment_type', orderBy: 'name ASC');
  }

  /// True bila nama tipe sudah dipakai (huruf besar/kecil diabaikan).
  /// [exceptId] diisi saat mengubah data agar baris itu sendiri tidak dihitung.
  Future<bool> masterGarmentTypeExists(String name, {int? exceptId}) async {
    final d = await db;
    final rows = await d.query(
      'ref_garment_type',
      columns: ['id'],
      where: 'LOWER(name) = LOWER(?) AND id != ?',
      whereArgs: [name.trim(), exceptId ?? -1],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// Menambah tipe pakaian baru (contoh: name 'shirt', slot 'top').
  Future<int> insertMasterGarmentType(String name, String slot) async {
    final d = await db;
    return d.insert('ref_garment_type', {
      'name': name,
      'garment_type': name,
      'slot': slot,
    });
  }

  /// Mengubah nama dan slot tipe pakaian berdasarkan id.
  Future<int> updateMasterGarmentType(int id, String name, String slot) async {
    final d = await db;
    return d.update(
      'ref_garment_type',
      {'name': name, 'garment_type': name, 'slot': slot},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Menghapus tipe pakaian berdasarkan id.
  Future<void> deleteMasterGarmentType(int id) async {
    final d = await db;
    await d.delete('ref_garment_type', where: 'id = ?', whereArgs: [id]);
  }

  // -- Warna (ref_color) --

  /// Semua warna, urut nama. Menyediakan key 'hex' sekaligus alias 'hex_code'
  /// agar kompatibel dengan pembaca tabel ML maupun UI Admin.
  Future<List<Map<String, dynamic>>> getMasterColors() async {
    final d = await db;
    final rows = await d.query('ref_color', orderBy: 'color_family ASC');
    return [
      for (final r in rows)
        {
          ...r,
          'hex_code': r['hex'],
        },
    ];
  }

  /// True bila nama warna sudah dipakai (huruf besar/kecil diabaikan).
  Future<bool> masterColorExists(String colorFamily, {int? exceptId}) async {
    final d = await db;
    final rows = await d.query(
      'ref_color',
      columns: ['id'],
      where: 'LOWER(color_family) = LOWER(?) AND id != ?',
      whereArgs: [colorFamily.trim(), exceptId ?? -1],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// Menambah warna baru (contoh: colorFamily 'red', hexCode '#D32F2F').
  Future<int> insertMasterColor(String colorFamily, String? hexCode) async {
    final d = await db;
    return d.insert('ref_color', {
      'color_family': colorFamily,
      'hex': hexCode,
    });
  }

  /// Mengubah nama dan kode hex warna berdasarkan id.
  Future<int> updateMasterColor(
    int id,
    String colorFamily,
    String? hexCode,
  ) async {
    final d = await db;
    return d.update(
      'ref_color',
      {'color_family': colorFamily, 'hex': hexCode},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Menghapus warna berdasarkan id.
  Future<void> deleteMasterColor(int id) async {
    final d = await db;
    await d.delete('ref_color', where: 'id = ?', whereArgs: [id]);
  }
}
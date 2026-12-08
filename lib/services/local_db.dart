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
import '../models/garment_labels.dart';
import '../models/saved_outfit.dart';
import 'color_family.dart';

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
  // Versi 6 dan 7 disiapkan untuk perubahan data lanjutan. Nomor versi tidak
  // diturunkan agar perangkat yang sudah membuka v7 tidak mengalami downgrade.
  // Versi 8 menambahkan referensi 8 kelas model dan pemetaan 16 warna ke
  // 14 warna tabel ML lama. Alias beige/other tetap disimpan agar FK aman.
  // Versi 9 menyiapkan outfit dan riwayat multi-item tanpa menghapus kolom
  // top/bottom lama yang masih dipakai UI.
  // Admin dikelola di website terpisah, bukan di database aplikasi.
  // Catatan: versi 1 adalah skema di assets/db/fashion_app.db.
  static const _version = 9;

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
    onConfigure: (d) => d.execute('PRAGMA foreign_keys = ON'),
    onCreate: (d, versi) => _buatTabelBaru(d, 0, versi),
    onUpgrade: _buatTabelBaru,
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
    if (versiLama < 8) {
      // Tabel referensi baru tidak menyentuh tabel ML. Warna kanonik dipetakan
      // ke 14 warna ML lewat ml_family sampai tabel ML 16 warna siap.
      await d.execute(
        'CREATE TABLE IF NOT EXISTS ref_model_class ('
        'model_class TEXT PRIMARY KEY, '
        'label TEXT NOT NULL, '
        'is_garment INTEGER NOT NULL DEFAULT 1)',
      );
      const modelClasses = <String, (String, int)>{
        'accessories': ('Aksesori', 1),
        'bag': ('Tas', 1),
        'bottomwear': ('Bawahan', 1),
        'footwear': ('Sepatu', 1),
        'one piece': ('Terusan', 1),
        'other': ('Lainnya', 0),
        'outerwear': ('Luaran', 1),
        'topwear': ('Atasan', 1),
      };
      for (final entry in modelClasses.entries) {
        await d.insert('ref_model_class', {
          'model_class': entry.key,
          'label': entry.value.$1,
          'is_garment': entry.value.$2,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }

      final colorColumns = await d.rawQuery('PRAGMA table_info(ref_color)');
      if (!colorColumns.any((c) => c['name'] == 'ml_family')) {
        await d.execute('ALTER TABLE ref_color ADD COLUMN ml_family TEXT');
      }
      if (!colorColumns.any((c) => c['name'] == 'is_active')) {
        await d.execute(
          'ALTER TABLE ref_color '
          'ADD COLUMN is_active INTEGER NOT NULL DEFAULT 1',
        );
      }
      const canonicalColors = <String, (String, String)>{
        'black': ('#1A1A1A', 'black'),
        'white': ('#F5F5F5', 'white'),
        'gray': ('#808080', 'gray'),
        'cream': ('#F2E3C6', 'beige'),
        'brown': ('#6B4423', 'brown'),
        'red': ('#C62828', 'red'),
        'maroon': ('#7B1F2B', 'red'),
        'pink': ('#E8A0BF', 'pink'),
        'orange': ('#E67E22', 'orange'),
        'yellow': ('#E6C229', 'yellow'),
        'green': ('#3E7C4F', 'green'),
        'olive': ('#6B8E23', 'green'),
        'teal': ('#00897B', 'blue'),
        'blue': ('#2F5D9E', 'blue'),
        'navy': ('#1A237E', 'blue'),
        'purple': ('#6A1B9A', 'purple'),
        'multicolor': ('#9E9E9E', 'multicolor'),
      };
      for (final entry in canonicalColors.entries) {
        await d.insert('ref_color', {
          'color_family': entry.key,
          'hex': entry.value.$1,
          'ml_family': entry.value.$2,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
      // Hanya 16 warna kanonik + multicolor yang aktif. Alias lama tetap ada
      // agar baris wardrobe lama dan foreign key tidak rusak.
      await d.execute('UPDATE ref_color SET is_active = 0');
      for (final entry in canonicalColors.entries) {
        await d.update(
          'ref_color',
          {'ml_family': entry.value.$2, 'is_active': 1},
          where: 'color_family = ?',
          whereArgs: [entry.key],
        );
      }
      await d.update(
        'ref_color',
        {'ml_family': 'beige', 'is_active': 0},
        where: 'color_family = ?',
        whereArgs: ['beige'],
      );
      await d.update(
        'ref_color',
        {'ml_family': 'other', 'is_active': 0},
        where: 'color_family = ?',
        whereArgs: ['other'],
      );
      await d.execute(
        "UPDATE ref_color SET ml_family = color_family "
        "WHERE ml_family IS NULL OR ml_family = ''",
      );

      // Data lama memakai nama warna 14 kelas. Pindahkan ke warna kanonik
      // terdekat sebelum query ML memakai ml_family.
      await d.update(
        'wardrobe_item',
        {'color_family': 'cream'},
        where: 'color_family = ?',
        whereArgs: ['beige'],
      );
      await d.update(
        'wardrobe_item',
        {'color_family': 'gray'},
        where: 'color_family IN (?, ?)',
        whereArgs: ['grey', 'other'],
      );

      final typeColumns = await d.rawQuery(
        'PRAGMA table_info(ref_garment_type)',
      );
      if (!typeColumns.any((c) => c['name'] == 'model_class')) {
        await d.execute(
          'ALTER TABLE ref_garment_type ADD COLUMN model_class TEXT',
        );
      }
      const typeToModelClass = <String, String>{
        'accessory': 'accessories',
        'bag': 'bag',
        'blazer': 'outerwear',
        'blouse': 'topwear',
        'body': 'topwear',
        'dress': 'one piece',
        'hat': 'accessories',
        'hoodie': 'topwear',
        'longsleeve': 'topwear',
        'outwear': 'outerwear',
        'pants': 'bottomwear',
        'polo': 'topwear',
        'shirt': 'topwear',
        'shoes': 'footwear',
        'shorts': 'bottomwear',
        'skirt': 'bottomwear',
        't_shirt': 'topwear',
        'top': 'topwear',
        'undershirt': 'topwear',
      };
      for (final entry in typeToModelClass.entries) {
        await d.update(
          'ref_garment_type',
          {'model_class': entry.value},
          where: 'garment_type = ?',
          whereArgs: [entry.key],
        );
      }
      await d.execute(
        'UPDATE ref_garment_type SET model_class = CASE slot '
        "WHEN 'top' THEN 'topwear' "
        "WHEN 'bottom' THEN 'bottomwear' "
        "WHEN 'onepiece' THEN 'one piece' "
        "WHEN 'outer' THEN 'outerwear' "
        "WHEN 'shoes' THEN 'footwear' "
        "WHEN 'headwear' THEN 'accessories' "
        "WHEN 'accessory' THEN 'accessories' "
        "WHEN 'bag' THEN 'bag' "
        "ELSE 'other' END "
        'WHERE model_class IS NULL',
      );

      final wardrobeColumns = await d.rawQuery(
        'PRAGMA table_info(wardrobe_item)',
      );
      for (final column in const {
        'model_class': 'TEXT',
        'classifier_version': 'TEXT',
        'color_confidence': 'REAL',
      }.entries) {
        if (!wardrobeColumns.any((c) => c['name'] == column.key)) {
          await d.execute(
            'ALTER TABLE wardrobe_item '
            'ADD COLUMN ${column.key} ${column.value}',
          );
        }
      }
      await d.execute(
        'UPDATE wardrobe_item SET model_class = ('
        'SELECT r.model_class FROM ref_garment_type r '
        'WHERE r.garment_type = wardrobe_item.garment_type) '
        'WHERE model_class IS NULL',
      );
      await d.execute(
        "UPDATE wardrobe_item SET classifier_version = 'legacy' "
        'WHERE classifier_version IS NULL',
      );
    }
    if (versiLama < 9) {
      // outfit_item tetap memakai primary key lama; slot/position hanya
      // metadata tambahan agar susunan outfit bisa lebih dari dua item.
      final outfitColumns = await d.rawQuery('PRAGMA table_info(outfit_item)');
      if (!outfitColumns.any((c) => c['name'] == 'slot')) {
        await d.execute('ALTER TABLE outfit_item ADD COLUMN slot TEXT');
      }
      if (!outfitColumns.any((c) => c['name'] == 'position')) {
        await d.execute(
          'ALTER TABLE outfit_item '
          'ADD COLUMN position INTEGER NOT NULL DEFAULT 0',
        );
      }
      await d.execute(
        'UPDATE outfit_item SET slot = ('
        'SELECT w.slot FROM wardrobe_item w '
        'WHERE w.id = outfit_item.wardrobe_item_id) '
        'WHERE slot IS NULL',
      );
      await d.execute(
        'UPDATE outfit_item SET position = ('
        'SELECT COUNT(*) FROM outfit_item oi2 '
        'WHERE oi2.outfit_id = outfit_item.outfit_id '
        'AND oi2.rowid < outfit_item.rowid)',
      );
      await d.execute(
        'CREATE INDEX IF NOT EXISTS idx_outfit_item_position '
        'ON outfit_item(outfit_id, position)',
      );

      // Riwayat lama tetap punya top_item_id/bottom_item_id untuk kompatibilitas.
      // Tabel anak menyimpan seluruh item, termasuk item tambahan di masa depan.
      await d.execute(
        'CREATE TABLE IF NOT EXISTS recommendation_history_item ('
        'history_id INTEGER NOT NULL '
        'REFERENCES recommendation_history(id) ON DELETE CASCADE, '
        'wardrobe_item_id INTEGER NOT NULL '
        'REFERENCES wardrobe_item(id) ON DELETE CASCADE, '
        'slot TEXT NOT NULL, '
        'position INTEGER NOT NULL, '
        'PRIMARY KEY (history_id, wardrobe_item_id), '
        'UNIQUE (history_id, position))',
      );
      await d.execute(
        'CREATE INDEX IF NOT EXISTS idx_history_item_history '
        'ON recommendation_history_item(history_id, position)',
      );
      await d.execute(
        'INSERT OR IGNORE INTO recommendation_history_item '
        '(history_id, wardrobe_item_id, slot, position) '
        'SELECT h.id, h.top_item_id, w.slot, 0 '
        'FROM recommendation_history h '
        'JOIN wardrobe_item w ON w.id = h.top_item_id',
      );
      await d.execute(
        'INSERT OR IGNORE INTO recommendation_history_item '
        '(history_id, wardrobe_item_id, slot, position) '
        'SELECT h.id, h.bottom_item_id, w.slot, 1 '
        'FROM recommendation_history h '
        'JOIN wardrobe_item w ON w.id = h.bottom_item_id',
      );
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
      'SELECT m.pred, m.p_non_formal, m.p_semi_formal, m.p_formal '
      'FROM ml_formality m '
      'JOIN ref_color c ON c.ml_family = m.color_family '
      'WHERE m.garment_type=? AND c.color_family=? AND m.gender=? '
      'AND m.age_group=? LIMIT 1',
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
      'SELECT m.style, m.prob FROM ml_style m '
      'JOIN ref_color c ON c.ml_family = m.color_family '
      'WHERE m.garment_type=? AND c.color_family=? AND m.gender=? '
      'AND m.age_group=? ORDER BY m.prob DESC',
      [type, color, gender, age],
    );
  }

  // ---------- Data user ----------

  /// Warna 14 kelas dari detektor dipetakan ke keluarga kanonik. `other`
  /// memakai warna terdekat dari hex agar tidak tersimpan sebagai warna khusus.
  static String canonicalColor(String color, String? colorHex) {
    if (color == 'multicolor') return color;
    return ColorFamily.byKeyOrAlias(color)?.key ??
        nearestColorFamily(colorFromHex(colorHex)).key;
  }

  Future<String?> _modelClassOf(DatabaseExecutor d, String type) async {
    final rows = await d.query(
      'ref_garment_type',
      columns: ['model_class'],
      where: 'garment_type = ?',
      whereArgs: [type],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['model_class'] as String?;
  }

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
    String? modelClass,
    String? classifierVersion,
    double? colorConfidence,
  }) async {
    final d = await db;
    return d.insert('wardrobe_item', {
      'owner_uid': ownerUid,
      'image_path': imagePath,
      'garment_type': type,
      'slot': slot,
      'color_family': canonicalColor(color, colorHex),
      'color_hex': colorHex,
      'detection_conf': confidence,
      'formality': formality,
      'style': style,
      'model_class': modelClass ?? await _modelClassOf(d, type),
      'classifier_version': classifierVersion ?? 'unknown',
      'color_confidence': colorConfidence,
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
        'color_family': canonicalColor(color, colorHex),
        'color_hex': colorHex,
        'formality': formality,
        'style': style,
        'model_class': await _modelClassOf(d, type),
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
      // Lapisan database juga menolak duplikat, bukan hanya tombol di UI.
      // Dua layar atau dua tap cepat tidak boleh membuat outfit yang sama dua kali.
      final existing = await _outfitIdForItems(t, itemIds, ownerUid);
      if (existing != null) return existing;

      final id = await t.insert('outfit', {
        'owner_uid': ownerUid,
        'name': name,
        'target_formality': formality,
        'match_score': score,
      });
      final slotRows = await t.query(
        'wardrobe_item',
        columns: ['id', 'slot'],
        where: 'id IN (${List.filled(itemIds.length, '?').join(',')})',
        whereArgs: itemIds,
      );
      final slots = {
        for (final row in slotRows) row['id'] as int: row['slot'] as String?,
      };
      for (var i = 0; i < itemIds.length; i++) {
        await t.insert('outfit_item', {
          'outfit_id': id,
          'wardrobe_item_id': itemIds[i],
          'slot': slots[itemIds[i]],
          'position': i,
        });
      }
      return id;
    });
  }

  /// ID outfit milik [ownerUid] dengan susunan item yang persis sama.
  /// Urutan item tidak penting karena dibandingkan sebagai himpunan.
  Future<int?> _outfitIdForItems(
    DatabaseExecutor d,
    List<int> itemIds,
    String ownerUid,
  ) async {
    if (itemIds.length < 2) return null;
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
    for (final entry in perOutfit.entries) {
      if (entry.value.length == target.length &&
          entry.value.containsAll(target)) {
        return entry.key;
      }
    }
    return null;
  }

  /// True bila sudah ada outfit tersimpan dengan susunan item yang sama.
  /// Dipakai agar tombol "Simpan Outfit" tidak membuat duplikat.
  Future<bool> outfitSaved(
    List<int> itemIds, {
    required String ownerUid,
  }) async {
    if (itemIds.length < 2) return false;
    final d = await db;
    return await _outfitIdForItems(d, itemIds, ownerUid) != null;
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
      'SELECT oi.outfit_id, oi.position, w.* FROM outfit_item oi '
      'JOIN outfit o ON o.id = oi.outfit_id '
      'JOIN wardrobe_item w ON w.id = oi.wardrobe_item_id '
      'WHERE o.owner_uid = ? '
      'ORDER BY oi.outfit_id DESC, oi.position ASC',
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

  /// Mencatat rekomendasi lama dua item. Dipertahankan agar pemanggil lama
  /// tetap kompatibel; implementasi baru mendukung daftar item.
  Future<void> logRecommendation({
    required String ownerUid,
    required int topId,
    required int bottomId,
    required String title,
    required String formality,
    required double score,
  }) => logRecommendationItems(
    ownerUid: ownerUid,
    itemIds: [topId, bottomId],
    title: title,
    formality: formality,
    score: score,
  );

  /// Mencatat satu riwayat rekomendasi multi-item. Dua item pertama tetap
  /// disimpan ke kolom lama top/bottom agar database dan UI versi lama aman.
  Future<void> logRecommendationItems({
    required String ownerUid,
    required List<int> itemIds,
    required String title,
    required String formality,
    required double score,
  }) async {
    if (itemIds.length < 2) return;
    final d = await db;
    await d.transaction((t) async {
      final historyId = await t.insert('recommendation_history', {
        'owner_uid': ownerUid,
        'top_item_id': itemIds[0],
        'bottom_item_id': itemIds[1],
        'title': title,
        'target_formality': formality,
        'match_score': score,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      for (var i = 0; i < itemIds.length; i++) {
        final item = await t.query(
          'wardrobe_item',
          columns: ['slot'],
          where: 'id = ? AND owner_uid = ?',
          whereArgs: [itemIds[i], ownerUid],
          limit: 1,
        );
        if (item.isEmpty) continue;
        await t.insert(
          'recommendation_history_item',
          {
            'history_id': historyId,
            'wardrobe_item_id': itemIds[i],
            'slot': item.first['slot'] as String,
            'position': i,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    });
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

    final historyIds = [for (final r in rows) r['id'] as int];
    final placeholders = List.filled(historyIds.length, '?').join(',');
    final itemRows = await d.rawQuery(
      'SELECT hi.history_id, hi.position, w.* '
      'FROM recommendation_history_item hi '
      'JOIN wardrobe_item w ON w.id = hi.wardrobe_item_id '
      'WHERE hi.history_id IN ($placeholders) '
      'ORDER BY hi.history_id DESC, hi.position ASC',
      historyIds,
    );
    final itemsPerHistory = <int, List<Garment>>{};
    for (final row in itemRows) {
      final historyId = row['history_id'] as int;
      itemsPerHistory
          .putIfAbsent(historyId, () => <Garment>[])
          .add(Garment.fromRow(row));
    }

    // Fallback untuk database lama yang belum memiliki baris anak.
    final fallbackIds = <int>{
      for (final r in rows) ...[
        r['top_item_id'] as int,
        r['bottom_item_id'] as int,
      ],
    }.toList();
    final fallbackRows = await d.query(
      'wardrobe_item',
      where:
          'owner_uid = ? AND id IN (${List.filled(fallbackIds.length, '?').join(',')})',
      whereArgs: [ownerUid, ...fallbackIds],
    );
    final fallbackById = {
      for (final row in fallbackRows) row['id'] as int: Garment.fromRow(row),
    };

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
          items:
              itemsPerHistory[r['id'] as int] ??
              [
                fallbackById[r['top_item_id']],
                fallbackById[r['bottom_item_id']],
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
      JOIN ref_color wc ON wc.color_family = w.color_family
      JOIN ref_color cc ON cc.color_family = c.color_family
      JOIN ml_pair_score p ON p.type_a=w.garment_type AND p.color_a=wc.ml_family
                          AND p.type_b=c.garment_type AND p.color_b=cc.ml_family
      WHERE c.slot=? AND c.formality=? ${filterGender ? "AND c.gender IN (?, 'unisex')" : ''} AND c.age_group=?
      GROUP BY c.garment_type, c.color_family ORDER BY score DESC LIMIT ?''',
      [...selectedIds, slot, formality, if (filterGender) gender, age, k],
    );
  }
}

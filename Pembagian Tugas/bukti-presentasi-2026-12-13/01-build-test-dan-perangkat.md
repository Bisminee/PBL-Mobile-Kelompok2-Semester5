# 01 - Build, Test, Perangkat, dan Database

## 1. Identitas build

| Item | Nilai | Status |
|---|---|---|
| Commit acuan | `51cc7bc` | `PRIMER` |
| Commit APK | `3d08182` | `PRIMER` |
| Build number | `2019` | `PRIMER` |
| Package | `com.example.sera_z` | `PRIMER` |
| Perangkat | SM-A325F | `PRIMER` |
| Android | 13 / SDK 33 | `PRIMER` |

Bukti mentah:

```text
raw/device-info.txt
```

## 2. Analyze dan test

Perintah yang dijalankan dari source dev terbaru:

```powershell
flutter analyze
flutter test
```

Hasil:

```text
flutter analyze : No issues found
flutter test    : 213 test lulus
```

Bukti mentah:

```text
raw/flutter-analyze.txt
raw/flutter-test.txt
```

### Kenapa angkanya 213

213 adalah jumlah test case yang dijalankan, bukan persentase cakupan kode.
Test tersebut mencakup unit test, widget test, database, outfit, profil, warna,
dan login. Jumlah ini tidak otomatis membuktikan semua alur perangkat berjalan.

### Batas bukti

- Tidak ada integration test lintas layar.
- Tidak ada CI.
- Uji perangkat hanya satu model.
- Test tidak menguji Firestore nyata.
- Test tidak membuktikan kualitas model ML.

## 3. Database pada APK dev

Ringkasan database dari APK 2019:

```text
user_version             : 7
wardrobe_item            : 30
outfit                   : 6
outfit_item              : 12
recommendation_history   : 7
recommendation_history_item : 14
ml_pair_score            : 51.352
ml_formality             : 1.596
ml_style                 : 4.788
ref_color                : 19
foreign_key_check        : kosong
integrity_check          : ok
```

Bukti mentah:

```text
raw/database-summary.txt
```

### Kenapa database masih versi 7

`dev` belum memuat migrasi database v8/v9. Yang ada di dev adalah skema v7.
Database v9, outfit multi-item, dan mapping 16 ke 14 berada di branch lokal
yang belum masuk dev.

Akibatnya:

- APK 2019 tidak boleh diklaim memakai database v9;
- fitur multi-item v9 belum aktif di APK;
- sebagian tabel v9 masih terlihat di file database perangkat karena pernah
  dibuka oleh build lokal, tetapi versi resminya sekarang 7.

### Sebaran data akun

Data di database terbagi per `owner_uid`. Untuk privasi, UID tidak ditulis di
dokumen ini.

| Kelompok akun | Item | Outfit | Preferensi |
|---|---:|---:|---|
| Akun yang sedang login | 6 | 0 | Kosong |
| Akun lain | 20 | 5 | Terisi |
| Mode Uji | 3 | 1 | Terisi |
| Akun lain | 1 | 0 | Kosong |

Angka ini menjelaskan kenapa preferensi akun yang sedang login tidak ada:
akun tersebut belum menyimpan outfit. Preferensi diturunkan dari outfit
tersimpan, bukan dari seluruh lemari.

## 4. Uji UI yang tersedia

### Admin Panel

Kode Admin Panel sudah dihapus pada PR #86. Test baru:

```text
test/profile_actions_test.dart
- Admin Panel tidak ada di aplikasi mobile
```

Log test ada di `raw/flutter-test.txt`. Screenshot baru tidak tersedia karena
perangkat terkunci saat pengambilan bukti. Ini dicatat sebagai keterbatasan
bukti visual.

### “Cara membaca” pada detail outfit

Bagian tersebut sudah dihapus pada PR #88. Test:

```text
test/outfit_detail_test.dart
- Cara membaca tidak ditemukan
```

## 5. Reproduksi

```powershell
flutter analyze
flutter test
flutter build apk --debug --build-number=2019
adb install -r build\app\outputs\flutter-apk\app-debug.apk
```

Untuk database:

```powershell
adb shell run-as com.example.sera_z cp `
  /data/user/0/com.example.sera_z/app_flutter/fashion_app.db `
  /sdcard/Download/fashion_app.db
```

## 6. Kesimpulan

Yang terbukti primer:

- APK 2019 terpasang;
- analyze bersih;
- 213 test lulus;
- database v7 dapat dibuka;
- integritas database baik;
- Admin Panel dihapus dari kode dan test.

Yang belum terbukti:

- kualitas classifier pada build ini;
- penulisan Firestore nyata;
- preferensi offline/online di perangkat;
- database v9 pada APK dev.

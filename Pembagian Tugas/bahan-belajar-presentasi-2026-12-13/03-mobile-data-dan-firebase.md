# 03 - Mobile, Data, dan Firebase

## 1. Gambaran arsitektur

Sera-Z adalah aplikasi Flutter dengan tiga lapisan utama:

```text
UI
-> state dan provider
-> service
-> model, database, dan perangkat
```

Lapisan UI:

- `lib/screens/` berisi layar per alur;
- `lib/widgets/` berisi widget reusable;
- `lib/config/` berisi tema, warna, ukuran, teks, rute, dan aset.

Lapisan state:

- Riverpod;
- `ProviderScope` di `main.dart`;
- provider layanan di `lib/services/providers.dart`.

Lapisan service:

- `camera_service.dart`;
- `garment_classifier.dart`;
- `color_extractor.dart`;
- `outfit_engine.dart`;
- `local_db.dart`;
- `recommender.dart`;
- `user_preferences.dart`;
- `saved_outfit_actions.dart`;
- `user_repository.dart`.

Lapisan data:

- SQLite lokal;
- file foto di perangkat;
- Firebase Auth;
- Firestore untuk metadata pengguna.

## 2. Titik masuk aplikasi

`lib/main.dart`:

1. memanggil `CameraService.init()`;
2. menjalankan `ProviderScope`;
3. menampilkan `MaterialApp.router`.

Routing memakai `go_router`:

```text
lib/config/app_router.dart   definisi rute
lib/config/app_routes.dart   path rute
```

Jika menambah layar, tambahkan rute di dua berkas itu.

## 3. Alur scan

```text
kamera atau galeri
-> bytes foto
-> preprocessForModel
-> GarmentClassifier.predictInput
-> extractColor
-> OutfitEngine.analyze
-> hasil deteksi
```

### Preprocessing

`preprocessForModel` di `garment_classifier.dart`:

1. decode gambar;
2. perbaiki rotasi EXIF dengan `bakeOrientation`;
3. resize sisi pendek menjadi 224;
4. center crop 224 x 224;
5. normalisasi piksel menjadi 0..1;
6. susun tensor NCHW `[1, 3, 224, 224]`.

Preprocessing dijalankan di isolate lewat `compute()` agar UI tidak membeku.
Ekstraksi warna juga dijalankan di isolate.

### Inferensi

`GarmentClassifier`:

- memuat `assets/models/yolo11n_cls.tflite`;
- membaca `assets/models/labels.txt`;
- memeriksa jumlah output model sama dengan jumlah label;
- menjalankan TFLite;
- memakai softmax jika output belum berjumlah 1;
- mengembalikan top-3 prediksi.

Model:

```text
input  : [1, 3, 224, 224] float32 NCHW
output : [1, 8] float32 softmax
label  : 8 kelas
ukuran : 6.184.812 byte
```

### Ambang

`outfit_engine.dart`:

```text
recognizedThreshold = 0,70
confidentThreshold  = 0,97
```

- di bawah 0,70 hasil dianggap tidak cukup jelas;
- di atas 0,97 hasil dianggap sangat yakin;
- pengguna tetap bisa mengoreksi jenis dan warna secara manual.

Alasan ambang 0,97: pada 661 gambar uji, confidence di atas 0,97 akurat sekitar
94,5 persen, sedangkan di bawahnya sekitar 57 persen. Angka ini berasal dari data
uji yang sama, jadi sedikit optimistis.

## 4. Warna

`color_extractor.dart` memakai CIELAB LCh, bukan HSV.

Alur:

1. decode gambar;
2. resize ke lebar 96;
3. ambil area tengah-atas;
4. buang piksel kulit;
5. buang latar putih murni;
6. ubah RGB ke CIELAB;
7. pisahkan zona netral dan kromatik;
8. cocokkan ke 16 keluarga warna internal;
9. hitung warna dominan dan proporsi.

Enam belas keluarga warna internal:

```text
black, white, gray, cream, brown, red, maroon, pink,
orange, yellow, green, olive, teal, blue, navy, purple
```

Tabel ML di SQLite memakai 14 warna. Konversi dilakukan oleh
`databaseFamilyForColor`.

Batas:

- crop tengah-atas kurang cocok untuk celana atau rok;
- warna ambigu seperti putih, abu-abu, dan pink sering salah;
- `multicolor` belum stabil;
- K-Means di Dart belum ada;
- validasi LCh hanya 45 foto dan belum punya holdout independen yang jelas.

## 5. Skor outfit

`OutfitEngine`:

1. memuat `ml_pair_score` sekitar 51 ribu baris;
2. menyimpan skor pasangan di memori;
3. mengambil formalitas dan style dari `ml_formality` dan `ml_style`;
4. menghitung skor pasangan;
5. memberi rekomendasi untuk slot yang kosong.

`recommender.dart`:

- menyusun maksimal tiga outfit per atasan atau bawahan;
- memakai fallback aturan harmoni jika skor tidak tersedia;
- menyaring outfit yang sudah disimpan.

Skor mentah pasangan sempit, sekitar 0,3 sampai 0,5. Karena itu aplikasi
menampilkan persentil, bukan skor mentah sebagai persen.

## 6. Database lokal

APK 2019 memakai SQLite **versi 7**. Branch lokal v9 tidak sama dengan APK.

Tabel utama:

```text
wardrobe_item
outfit
outfit_item
recommendation_history
recommendation_history_item
app_preference
ref_color
ref_garment_type
ml_pair_score
ml_formality
ml_style
```

Data pada APK 2019:

| Tabel | Jumlah |
|---|---:|
| wardrobe_item | 30 |
| outfit | 6 |
| outfit_item | 12 |
| recommendation_history | 7 |
| recommendation_history_item | 14 |
| ml_pair_score | 51.352 |
| ml_formality | 1.596 |
| ml_style | 4.788 |
| ref_color | 19 |

Integritas:

```text
foreign_key_check : kosong
integrity_check   : ok
user_version      : 7
```

Kenapa v9 tidak aktif:

- `dev` masih v7;
- v9 dan outfit multi-item ada di branch lokal;
- APK 2019 tidak memuat migrasi v9;
- jangan mengklaim v9 sudah berjalan di APK.

## 7. Data per akun

Database memakai `owner_uid`.

Pada snapshot bukti:

| Akun | Item | Outfit | Preferensi |
|---|---:|---:|---|
| Akun yang login | 6 | 0 | Kosong |
| Akun lain | 20 | 5 | Terisi |
| Mode Uji | 3 | 1 | Terisi |
| Akun lain | 1 | 0 | Kosong |

Akun yang dipakai untuk bukti belum punya outfit, jadi preferensinya kosong.
Preferensi diturunkan dari outfit, bukan dari seluruh lemari.

## 8. Firebase

Yang dipakai:

- Firebase Auth untuk login Google;
- Firestore untuk dokumen pengguna dan metadata preferensi.

Yang tidak disimpan di Firestore:

- foto pakaian;
- file lemari;
- outfit lengkap;
- riwayat rekomendasi.

Alur preferensi:

```text
simpan outfit
-> preferensi lokal dihitung
-> startup berikutnya memuat lokal dan cloud
-> pilih data yang lebih baru
-> simpan lokal
-> coba simpan cloud
```

`UserPreferences` menyimpan:

```text
preferred_colors
preferred_formality
preferred_styles
preferred_slots
source
schema_version
updated_at
```

Ranking rekomendasi belum memakai preferensi. Preferensi baru metadata.

## 9. Offline

Klaim yang benar:

```text
Lemari, foto, dan outfit tetap lokal. Jika cloud gagal, aplikasi memakai data
lokal.
```

Klaim yang belum benar:

```text
Notifikasi offline sudah diuji di perangkat.
Firestore sudah terisi.
```

Yang sudah ada:

- unit test untuk pemilihan preferensi lokal atau cloud;
- kode notifikasi offline di Home;
- penanganan error agar aplikasi tidak crash.

Yang belum:

- uji matikan internet di perangkat;
- screenshot notifikasi;
- cek dokumen `profiles/{uid}` di Console;
- deploy rules yang terverifikasi.

## 10. Keamanan dan privasi

- Jangan commit `google-services.json`, API key, atau database pengguna.
- Jangan commit foto asli atau UID mentah.
- Firestore rules harus membatasi akses per `uid`.
- Data lemari tetap di perangkat.
- Hapus akun perlu aturan dan bukti server; belum diverifikasi.
- Login Google sudah berhasil di perangkat, tetapi bukan bukti rules.

## 11. Performa

Yang perlu dijelaskan:

- preprocessing di isolate agar UI tidak macet;
- model 6,18 MB;
- inferensi 224 x 224 ringan;
- DB sekitar 5 MB pada snapshot;
- preload 51 ribu skor saat start;
- waktu scan aktual belum diukur secara formal di perangkat.

Jangan mengklaim angka latency tanpa pengukuran.

## 12. Pertanyaan mobile yang sering muncul

### Kenapa memakai Riverpod?

Karena state auth, lemari, rekomendasi, dan preferensi perlu dibagi antar layar
tanpa meneruskan parameter berlapis-lapis.

### Kenapa memakai go_router?

Karena alur aplikasi panjang dan perlu rute bernama serta kembali ke layar
tertentu.

### Kenapa TFLite?

Karena target perangkat Android dan model harus berjalan on-device tanpa upload
foto.

### Kenapa NCHW?

Karena model hasil ekspor memakai layout NCHW dan preprocessing Flutter
menyusun tensor dalam urutan itu.

### Kenapa database tidak di cloud?

Karena privasi dan kebutuhan offline. Firestore hanya untuk metadata.

### Apakah Firebase sudah terbukti?

Belum untuk penulisan data. Yang sudah terbukti adalah login Google di
perangkat. Penulisan Firestore, rules, dan offline notification belum punya
bukti primer.

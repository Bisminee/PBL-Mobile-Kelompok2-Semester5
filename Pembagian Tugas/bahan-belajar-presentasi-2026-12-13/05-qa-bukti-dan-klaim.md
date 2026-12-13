# 05 - QA, Bukti, dan Klaim

## 1. Prinsip QA

Bedakan tiga hal:

```text
kode ada
unit test lulus
fitur terbukti di perangkat
```

Ketiganya bukan hal yang sama. Dokumen ini memakai status:

| Status | Arti |
|---|---|
| `PRIMER` | Diukur pada build/perangkat yang sama |
| `SEKUNDER` | Berasal dari laporan lama, tidak dijalankan ulang |
| `TERBATAS` | Ada bukti, tetapi sampel atau metodenya belum kuat |
| `BELUM` | Belum ada bukti |
| `TIDAK BERLAKU` | Angka ada, tetapi untuk model/data berbeda |

## 2. Bukti build

| Item | Nilai | Status |
|---|---|---|
| Source acuan | `dev` 51cc7bc | `PRIMER` |
| APK | build 2019 | `PRIMER` |
| Perangkat | SM-A325F | `PRIMER` |
| Android | 13, SDK 33 | `PRIMER` |
| Analyze | bersih | `PRIMER` |
| Test | 213 lulus | `PRIMER` |
| Database | SQLite v7 | `PRIMER` |
| Integritas DB | `ok` | `PRIMER` |

Bukti:

```text
raw/flutter-analyze.txt
raw/flutter-test.txt
raw/device-info.txt
raw/database-summary.txt
```

## 3. Cakupan test otomatis

213 test mencakup:

- unit test warna dan harmoni;
- unit test outfit;
- test database;
- test classifier;
- widget test profil;
- test detail outfit;
- test preferensi;
- test login.

Yang tidak dicakup:

- integration test lintas layar;
- Firebase nyata;
- kamera fisik;
- multi-perangkat;
- field test ML;
- pengujian offline di perangkat.

Jadi 213 test bukan bukti bahwa semua alur berjalan di HP.

## 4. Bukti database

DB APK 2019:

```text
user_version          : 7
wardrobe_item         : 30
outfit                : 6
outfit_item           : 12
recommendation_history: 7
history_item          : 14
ml_pair_score         : 51.352
ml_formality          : 1.596
ml_style              : 4.788
ref_color             : 19
foreign_key_check     : kosong
integrity_check       : ok
```

Catatan:

- DB dibagi per `owner_uid`;
- akun yang login punya 6 item, 0 outfit, preferensi kosong;
- database v9 tidak aktif di APK;
- branch lokal v9 tidak boleh dicampur dengan bukti APK.

## 5. Black-box lama

Laporan:

```text
Pembagian Tugas/hasil-uji-fungsional.md
PR #79
```

Build lama:

```text
dev 0c49028
201 test
```

Hasil:

```text
34 kasus
25 lulus
5 gagal
4 belum
```

Jangan memakai status ini untuk build 2019 tanpa menjalankan ulang.

Bug yang sudah diperbaiki setelah laporan:

- login tanpa internet: PR #82;
- onboarding berulang: PR #80;
- layar merah dialog: PR #81;
- Admin Panel: PR #86;
- hapus akun: PR #83, tetapi rules belum diverifikasi.

## 6. Matriks klaim

| Klaim | Status | Bukti |
|---|---|---|
| APK 2019 terpasang | `PRIMER` | device-info |
| Analyze bersih | `PRIMER` | flutter-analyze |
| 213 test lulus | `PRIMER` | flutter-test |
| Admin Panel dihapus | `PRIMER` | test dan PR #86 |
| “Cara membaca” dihapus | `PRIMER` | test dan PR #88 |
| Model 8 kelas terpasang | `PRIMER` | model-info |
| Akurasi 8 kelas 87,43 persen | `TERBATAS` | 2.713 foto katalog |
| Database v7 | `PRIMER` | database-summary |
| Database v9 di APK | `TIDAK BERLAKU` | v9 branch lokal |
| Multi-item v9 di APK | `TIDAK BERLAKU` | v9 branch lokal |
| 94,34 persen untuk app 8 kelas | `TIDAK BERLAKU` | model 9 kelas lama |
| Warna 71,1 persen | `TERBATAS` | 45 foto |
| Review warna 44 persen | `TERBATAS` | review round 1 |
| Segmenter 32 persen | `TERBATAS` | review round 1 |
| MLP AUC 0,570 | `SEKUNDER` | notebook, bukan app |
| 51.352 skor pasangan | `PRIMER` | database |
| Login Google | `PRIMER` | sesi perangkat |
| Preferensi cloud | `BELUM` | belum ada bukti Console |
| Offline notification | `BELUM` | unit test saja |
| Rules Firestore | `BELUM` | belum diverifikasi |
| Hapus akun | `BELUM` | rules belum pasti |
| Dua atau tiga perangkat | `BELUM` | baru satu perangkat |
| Field test | `BELUM` | belum ada foto lapangan |

## 7. Jawaban jika ditanya “sudah diuji?”

Jawab dengan tiga tingkat:

```text
Secara otomatis, 213 test lulus dan analyze bersih. Secara perangkat, APK 2019
sudah berjalan di SM-A325F. Untuk Firestore nyata, offline notification, dan
field test, kami belum punya bukti, jadi belum kami klaim.
```

Jangan menjawab:

```text
Semua sudah diuji.
```

## 8. Bukti yang belum ada

- screenshot profil terbaru: perangkat terkunci saat pengambilan;
- screenshot Firestore Console;
- log offline notification;
- field test 8 kelas;
- test lintas perangkat;
- deploy rules;
- uji hapus akun di server;
- performa latency formal.

## 9. Rencana QA sebelum presentasi

1. Simpan minimal satu outfit di akun demo.
2. Deploy rules Firestore.
3. Simpan outfit saat online.
4. Cek dokumen `profiles/{uid}`.
5. Matikan internet, buka aplikasi, ambil screenshot.
6. Hidupkan internet, buka aplikasi, cek Console.
7. Jalankan ulang TS/TC P0.
8. Perbarui laporan black-box ke build 2019.
9. Jangan menaikkan klaim sebelum bukti ada.

## 10. Risiko yang harus disebut

- Akurasi katalog bukan akurasi lapangan.
- Test set 8 kelas dibuat ulang, bukan dari log training resmi.
- `outerwear` dan `one piece` sampelnya kecil.
- Firebase belum terbukti menulis.
- APK memakai v7, bukan v9.
- Belum ada integration test.
- Belum ada CI.
- Hanya satu perangkat.

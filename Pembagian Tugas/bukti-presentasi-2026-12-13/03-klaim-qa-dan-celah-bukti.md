# 03 - Klaim, QA, dan Celah Bukti

Dokumen ini adalah daftar klaim yang boleh dipakai, yang harus dibatasi, dan
yang belum punya bukti.

## 1. Matriks klaim

| Klaim | Status | Bukti |
|---|---|---|
| APK 2019 terpasang | `PRIMER` | `raw/device-info.txt` |
| Analyze bersih | `PRIMER` | `raw/flutter-analyze.txt` |
| 213 test lulus | `PRIMER` | `raw/flutter-test.txt` |
| Admin Panel dihapus | `PRIMER` | test `profile_actions_test.dart`, PR #86 |
| “Cara membaca” dihapus | `PRIMER` | test `outfit_detail_test.dart`, PR #88 |
| Model 8 kelas terpasang | `PRIMER` | `raw/model-info.txt`, `labels.txt` |
| Akurasi model 8 kelas | `TERBATAS` | 87,43 persen pada 2.713 foto katalog; bukan lapangan |
| Database dev v7 | `PRIMER` | `raw/database-summary.txt` |
| Database v9 aktif di APK | `TIDAK BERLAKU` | v9 hanya branch lokal |
| Multi-item v9 aktif di APK | `TIDAK BERLAKU` | hanya branch lokal |
| Akurasi app 8 kelas 94,34% | `TIDAK BERLAKU` | 94,34% milik model 9 kelas lama |
| Warna 71,1% | `TERBATAS` | PR #75, 45 foto |
| Review warna 44% | `TERBATAS` | review round 1 |
| Segmenter 32% | `TERBATAS` | review round 1, belum ada model |
| MLP AUC 0,570 | `SEKUNDER` | PR #77, belum dipakai app |
| 51.352 skor pasangan | `PRIMER` | database |
| Preferensi akun aktif kosong | `PRIMER` | database, akun belum punya outfit |
| Preferensi terunggah ke Firestore | `BELUM` | belum ada bukti Console |
| Notifikasi offline preferensi | `BELUM` | unit test ada, perangkat belum |
| Rules Firestore aktif | `BELUM` | belum diverifikasi/deploy |
| Login Google berhasil | `PRIMER` | sesi Google aktif di perangkat |
| Hapus akun berhasil | `BELUM` | rules belum diverifikasi |
| Dua atau tiga perangkat | `BELUM` | baru satu perangkat |

## 2. Status QA lama

Laporan black-box:

```text
Pembagian Tugas/hasil-uji-fungsional.md
PR #79
```

Build yang diuji:

```text
dev 0c49028
APK lama
201 test
```

Hasil lama:

```text
34 kasus
25 lulus
5 gagal
4 belum
```

Jangan memakai angka ini sebagai status build 2019 tanpa menjalankan ulang.
Beberapa bug sudah diperbaiki setelah laporan:

- BUG-01 login tanpa internet: PR #82;
- BUG-02 onboarding berulang: PR #80;
- BUG-04 layar merah dialog: PR #81;
- BUG-03 Admin Panel: PR #86;
- BUG-11 hapus akun: PR #83, tetapi rules belum tentu di-deploy.

## 3. TS/TC yang harus dijalankan pada build 2019

### P0 untuk presentasi

| TS | TC | Bukti yang harus diambil |
|---|---|---|
| TS-01 Login | Google login berhasil | Screenshot Home + logcat |
| TS-01 | Sesi bertahan setelah restart | Screenshot |
| TS-01 | Logout | Screenshot Login |
| TS-02 Onboarding | Onboarding hanya sekali | Screenshot pembukaan kedua |
| TS-03 Scan | Kamera ambil foto | Screenshot preview |
| TS-03 | Galeri dan crop | Screenshot |
| TS-03 | Deteksi >=70% | Screenshot hasil |
| TS-03 | Simpan ke lemari | Screenshot lemari |
| TS-04 Lemari | Edit atribut | Screenshot sebelum/sesudah |
| TS-04 | Hapus item | Screenshot |
| TS-05 Rekomendasi | Simpan outfit | Screenshot |
| TS-05 | Outfit tersimpan | Screenshot |
| TS-05 | Riwayat | Screenshot |
| TS-06 Firebase | Simpan outfit memicu preferences | Screenshot Console |
| TS-06 | Startup offline | Screenshot notifikasi |
| TS-06 | Startup online | Screenshot Console |
| TS-07 Admin | Admin Panel tidak ada | Screenshot Profil |
| TS-07 | Dialog edit tidak merah | Screenshot |
| TS-08 Ukuran layar | 390, 768, 1024 | Screenshot |

### P1

| TS | TC |
|---|---|
| TS-09 Error | Kamera ditolak |
| TS-09 | Model gagal dimuat |
| TS-09 | Firestore permission-denied |
| TS-10 Regresi | Analyze dan 213 test |
| TS-11 Data | Upgrade/backup database |
| TS-12 Akun | Ganti akun dan hapus akun |

## 4. Celah bukti

### Firebase

Belum ada bukti primer bahwa:

- rules sudah di-deploy;
- `users/{uid}` dibuat;
- `profiles/{uid}` dibuat;
- `preferences` terisi;
- upload dari startup berhasil.

Kode dan test unit ada, tetapi bukan bukti server.

### Preferensi

Akun yang sedang login memiliki:

```text
6 item lemari
0 outfit
preferences kosong
```

Karena preferensi diturunkan dari outfit, tidak ada data yang perlu diunggah.
Ini bukan kegagalan upload.

### Klasifikasi 8 kelas

Model 8 kelas sudah diuji pada test set katalog: accuracy 87,43 persen,
macro F1 79,65 persen, top-3 98,12 persen, 2.713 foto. Hasil ini bukan bukti
performa foto lapangan. Angka 94,34 persen tetap hanya untuk model 9 kelas lama.

### Segmenter

Belum ada model student, belum ada integrasi, dan belum ada bukti kualitas
mask pada APK.

### Database

APK memakai v7. Fitur v9 ada di branch lokal dan tidak boleh diklaim aktif.

## 5. Solusi sebelum presentasi

1. Simpan minimal satu outfit pada akun yang akan didemokan.
2. Deploy `firestore.rules`.
3. Simpan outfit saat online.
4. Cek `profiles/{uid}.preferences` di Console.
5. Matikan internet lalu buka aplikasi untuk menguji notifikasi.
6. Hidupkan internet lalu buka aplikasi untuk menguji upload.
7. Ambil screenshot setiap langkah.
8. Jalankan ulang TS/TC P0.
9. Perbarui laporan black-box dengan status build 2019.
10. Jangan memakai angka 94,34 persen untuk model 8 kelas.

## 6. Sumber

| Sumber | Dipakai untuk |
|---|---|
| `raw/flutter-analyze.txt` | Analyze |
| `raw/flutter-test.txt` | 213 test |
| `raw/device-info.txt` | APK dan perangkat |
| `raw/database-summary.txt` | Database dan jumlah tabel |
| `raw/model-info.txt` | Model 8 kelas |
| `ml/reports/validasi-warna-m62.md` | Warna |
| `ml/reports/val_warna_nyata.csv` | Ground truth warna |
| `ml/reports/hasil_evaluasi_warna_m62.csv` | Prediksi warna |
| `ml/reports/model3_mlp_notebook_metrics.json` | MLP |
| `ml/reports/model1_test_summary.json` | Model 9 kelas lama |
| `Pembagian Tugas/hasil-uji-fungsional.md` | Black-box lama |
| PR #75, #76, #77, #79, #80, #81, #82, #83, #84, #85, #86, #88 | Bukti perubahan |
| `ai-context/rencana-setelah-jobsheet-04.md` | Review warna/segmenter, tetapi tidak tracked |

## 7. Kesimpulan

Bukti yang siap:

- build dan test;
- database v7 dan integritasnya;
- model 8 kelas dan ukurannya;
- penghapusan admin;
- penghapusan panduan warna.

Bukti yang belum siap:

- performa model 8 kelas pada foto lapangan;
- penulisan Firestore;
- preferensi offline/online di perangkat;
- segmenter;
- database v9 di APK.

Jangan menulis “sudah diuji” untuk kelompok kedua sampai bukti baru dibuat.

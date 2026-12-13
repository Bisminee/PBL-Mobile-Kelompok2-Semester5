# Bukti Presentasi Sera-Z

Tanggal: 13 Desember 2026

Paket ini berisi bukti untuk bahan belajar dan presentasi. Dokumen ini bukan
bahan belajar final. Tujuannya agar setiap angka dan klaim bisa diperiksa dulu.

## Snapshot yang diuji

| Item | Nilai |
|---|---|
| Branch acuan | `origin/dev` |
| Commit dev | `51cc7bc` |
| APK terpasang | `2019` |
| Perangkat | SM-A325F, Android 13, SDK 33 |
| `flutter analyze` | Bersih |
| `flutter test` | 213 test lulus |
| Database aplikasi | SQLite versi 7 |
| Model aplikasi | YOLO11n-cls TFLite, 8 label |

Catatan: APK 2019 dibangun dari branch `fix/remove-color-reading` commit
`3d08182`. Commit dev `51cc7bc` adalah merge commit perubahan yang sama.

## Status bukti

| Status | Arti |
|---|---|
| `PRIMER` | Diukur langsung pada build/perangkat ini |
| `SEKUNDER` | Berasal dari laporan/PR sebelumnya, tidak dijalankan ulang |
| `TERBATAS` | Ada bukti, tetapi sampel atau metodenya belum kuat |
| `BELUM` | Belum ada bukti yang cukup |
| `TIDAK BERLAKU` | Angka ada, tetapi untuk model/data yang berbeda |

## Temuan utama

1. `flutter analyze` bersih dan 213 test lulus pada source dev terbaru.
2. APK 2019 berjalan di SM-A325F.
3. Admin Panel tidak ada di kode dan test.
4. Database dev masih versi 7, bukan versi 9.
5. Angka `94,34%` berasal dari model 9 kelas lama, bukan model 8 kelas yang
   terpasang di aplikasi.
6. Angka warna `71,1%` berasal dari 45 foto dan belum memiliki holdout
   independen yang jelas.
7. MLP AUC `0,5701` berasal dari notebook dan belum dipakai di aplikasi.
8. Segmenter belum memiliki model terlatih atau integrasi aplikasi.
9. Preferensi akun aktif kosong karena akun tersebut belum punya outfit
   tersimpan.
10. Bukti penulisan ke Firestore belum tersedia.

## Isi paket

| Berkas | Isi |
|---|---|
| `01-build-test-dan-perangkat.md` | Build, test, perangkat, database |
| `02-ml-angka-dan-alasan.md` | Angka ML, penyebab, solusi |
| `03-klaim-qa-dan-celah-bukti.md` | Matriks klaim, TS/TC, celah |
| `raw/flutter-analyze.txt` | Log analyze |
| `raw/flutter-test.txt` | Log test |
| `raw/device-info.txt` | Model dan versi Android/APK |
| `raw/database-summary.txt` | Ringkasan database tanpa data pribadi |
| `raw/model-info.txt` | Ukuran, hash, dan label model |
| `raw/model-8-kelas-metadata.json` | Metadata ekspor model 8 kelas |
| `raw/model-8-kelas-labels.txt` | Label model 8 kelas |
| `raw/drive-164-inventory.txt` | Hasil pemeriksaan folder Drive |

Rahasia, email, UID mentah, foto pengguna, dan database pengguna tidak
di-commit.

## Urutan pemeriksaan

1. Baca `01-build-test-dan-perangkat.md`.
2. Baca `02-ml-angka-dan-alasan.md`.
3. Cek `03-klaim-qa-dan-celah-bukti.md`.
4. Bandingkan dengan raw log.
5. Tandai klaim yang masih `BELUM` sebelum bahan belajar dibuat.

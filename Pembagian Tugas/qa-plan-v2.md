# Rencana Pengujian QA/QC Sera-Z v2

Versi: 2.0
Tanggal: 4 Desember 2026
Disusun oleh: Bisma Adhiaksa
Menggantikan: `Pembagian Tugas/qa-plan.old.md`
Baseline: `dev` setelah PR #69

## 1. Ruang lingkup

Pengujian mencakup alur aplikasi Android setelah perubahan terbaru:

- pemisahan data lokal per akun;
- foto per uid dan klaim data lama;
- preferensi akun dan sinkronisasi metadata Firestore;
- kamera, retake, dan pesan error;
- model YOLO 8 kelas dan ambang 70 persen;
- koreksi jenis, style, dan warna;
- lemari, outfit tersimpan, dan riwayat;
- profil, logout, dan hapus akun;
- admin master data;
- performa dan kompatibilitas perangkat.

Di luar ruang lingkup:

- iOS;
- web;
- pengujian beban multi-pengguna;
- akurasi model pada data latih.

## 2. Alat pengujian

| Alat | Fungsi |
|---|---|
| Espresso | Smoke test native Android: activity dan FlutterView tampil |
| `integration_test` Flutter | Uji alur aplikasi pada perangkat/emulator |
| `flutter_test` | Unit dan widget test |
| `flutter analyze` | Analisis statis |
| Perangkat fisik | Uji kamera, izin, penyimpanan, dan tampilan |

Catatan: Espresso tidak dapat menguji widget Flutter secara langsung. Alur Flutter menggunakan `integration_test`.

## 3. Lingkungan

| Item | Keterangan |
|---|---|
| Perangkat | Minimal 3 perangkat/versi Android |
| Sistem | Android 11, 13, dan 15 bila tersedia |
| Jaringan | Wi-Fi, offline, dan koneksi tidak stabil |
| Data | Akun A dan B, minimal 10 item, 2 outfit, 1 foto non-pakaian |
| Build | APK debug dari `dev` |
| Penyimpanan | Google Drive untuk artefak ML, penyimpanan lokal untuk QA |

## 4. Kriteria lulus

1. Tidak ada crash pada alur utama.
2. `flutter analyze` bersih.
3. Seluruh unit/widget test lulus.
4. Smoke test Espresso lulus.
5. Integration test boot lulus.
6. Tidak ada data akun A yang terlihat pada akun B.
7. Model 8 kelas dapat dimuat dan ambang 70 persen bekerja.
8. Semua bug prioritas tinggi tertutup sebelum demo.

## 5. Skenario pengujian

| ID | Skenario | Prioritas | Otomasi |
|---|---|---|---|
| TS-01 | Aplikasi Android dapat dibuka | Tinggi | Espresso |
| TS-02 | Autentikasi dan sesi | Tinggi | Manual + integration |
| TS-03 | Isolasi data akun A/B | Kritis | Manual + unit |
| TS-04 | Migrasi dan klaim data lama | Kritis | Manual + unit |
| TS-05 | Kamera, crop, dan retake | Tinggi | Manual + widget |
| TS-06 | Klasifikasi 8 kelas dan ambang | Tinggi | Manual + unit |
| TS-07 | Lemari dan edit atribut | Tinggi | Widget + manual |
| TS-08 | Rekomendasi dan outfit tersimpan | Tinggi | Widget + manual |
| TS-09 | Koreksi style dan warna | Tinggi | Widget + manual |
| TS-10 | Profil, preferensi, logout, hapus akun | Tinggi | Manual + unit |
| TS-11 | Admin master data | Tinggi | Manual, diblokir PR #36 |
| TS-12 | Offline, error, performa, kompatibilitas | Sedang | Manual |

## 6. Test case

### 6.1 Aplikasi dan autentikasi

| ID | Langkah | Hasil yang diharapkan | Otomasi |
|---|---|---|---|
| TC-001 | Pasang APK, buka aplikasi | MainActivity dan FlutterView tampil | Espresso |
| TC-002 | Tunggu splash selesai | Masuk onboarding/login | Integration |
| TC-003 | Login akun Google A | Masuk Home, nama/email sesuai | Manual |
| TC-004 | Pilih mode uji | Masuk Home tanpa Firebase | Manual |
| TC-005 | Tutup paksa lalu buka ulang | Sesi A tetap aktif | Manual |
| TC-006 | Logout dari profil | Kembali ke Login, rute privat tertutup | Manual |
| TC-007 | Buka `/admin` sebagai pengguna biasa | Diarahkan ke Home | Unit/route |

### 6.2 Isolasi akun dan migrasi

| ID | Langkah | Hasil yang diharapkan | Otomasi |
|---|---|---|---|
| TC-010 | Akun A: tambah 10 pakaian, 2 outfit, buka rekomendasi | Data A tersimpan | Manual |
| TC-011 | Logout A, login B | Lemari, outfit, riwayat, dan preferensi B kosong | Manual |
| TC-012 | Login A kembali | Data A tampil utuh | Manual |
| TC-013 | Periksa folder foto | Foto A di folder uid A, foto B di folder uid B | Manual |
| TC-014 | Klaim data lama dari banner Lemari | Item dan foto pindah ke uid aktif | Manual |
| TC-015 | Periksa `profiles/{uid}.preferences` | Hanya metadata, bukan pakaian/foto | Manual |
| TC-016 | Hapus akun B | Data lokal, foto, dan profil B terhapus | Manual |
| TC-017 | Setelah hapus B, login A | Data A tidak terpengaruh | Manual |
| TC-018 | Uji migrasi DB v5 ke v6/v7 | Data user dan 16 warna tetap konsisten | Unit |

### 6.3 Kamera dan deteksi

| ID | Langkah | Hasil yang diharapkan | Otomasi |
|---|---|---|---|
| TC-020 | Ambil foto | Pratinjau tampil | Manual |
| TC-021 | Tekan Ambil Ulang | Kamera baru terbuka dan bisa mengambil foto | Manual |
| TC-022 | Pilih foto galeri, crop, gunakan | Foto masuk analisis | Manual |
| TC-023 | Tolak izin kamera | Pesan Bahasa Indonesia dan tombol pengaturan | Widget/manual |
| TC-024 | Foto dengan confidence di bawah 70 persen | Layar `Pakaian tidak terdeteksi` | Unit |
| TC-025 | Simpan hasil deteksi | Item masuk Lemari dengan 8 kelas | Manual/widget |
| TC-026 | Foto non-pakaian | Tidak disimpan sebagai pakaian valid | Manual |

### 6.4 Lemari, rekomendasi, dan outfit

| ID | Langkah | Hasil yang diharapkan | Otomasi |
|---|---|---|---|
| TC-030 | Cari dan filter Lemari | Daftar menyesuaikan | Widget |
| TC-031 | Edit jenis, warna, formalitas, style | Perubahan tersimpan dan tampil | Widget |
| TC-032 | Tekan lama pakaian | Menu Lihat/Edit/Hapus tampil | Widget/manual |
| TC-033 | Buka rekomendasi per piece | Maksimal 3 outfit per item | Unit/widget |
| TC-034 | Buka detail outfit | Warna, styling, dan alasan tampil | Widget |
| TC-035 | Simpan outfit | Outfit masuk tersimpan dan riwayat | Widget |
| TC-036 | Ubah nama/formalitas outfit | Perubahan tersimpan | Manual |
| TC-037 | Hapus outfit | Outfit hilang, pakaian tetap ada | Widget |

### 6.5 Warna dan style

| ID | Langkah | Hasil yang diharapkan | Otomasi |
|---|---|---|---|
| TC-040 | Koreksi jenis pakaian | Formalitas/style dihitung ulang | Unit/widget |
| TC-041 | Koreksi warna dominan | Warna gambar tetap tampil, warna pilihan tersimpan | Widget |
| TC-042 | Pilih style manual | Style tidak tertimpa saat jenis/warna berubah | Unit/widget |
| TC-043 | Uji warna navy, maroon, olive, teal | Tidak salah masuk keluarga yang tidak sesuai | Unit |

### 6.6 Profil dan admin

| ID | Langkah | Hasil yang diharapkan | Otomasi |
|---|---|---|---|
| TC-050 | Ubah nama profil | Nama berubah di Auth dan Firestore | Manual |
| TC-051 | Ubah preferensi notifikasi | Tersimpan lokal per uid | Unit/widget |
| TC-052 | Logout dan login ulang | Profil sesuai akun | Manual |
| TC-060 | Admin: tambah jenis pakaian | Data muncul di daftar | Manual, diblokir |
| TC-061 | Admin: tambah/ubah/hapus warna | Perubahan tersimpan | Manual, diblokir |
| TC-062 | Admin: pengguna biasa membuka rute | Ditolak dan diarahkan ke Home | Unit/route |
| TC-063 | Migrasi master data v6 | Data user, preferensi, dan tabel referensi aman | Unit, diblokir PR #36 |

### 6.7 Non-fungsional

| ID | Langkah | Hasil yang diharapkan | Otomasi |
|---|---|---|---|
| TC-070 | Jalankan alur dalam mode offline | Tidak crash; data lokal tetap tampil | Manual |
| TC-071 | Ukur latensi 5 foto | Rata-rata di bawah 3 detik | Manual |
| TC-072 | Ukur ukuran model | Di bawah 20 MB | Manual |
| TC-073 | Uji 3 perangkat/versi Android | Tidak ada crash atau layout rusak | Manual |
| TC-074 | Uji layar 320 px | Tidak ada overflow | Widget/manual |
| TC-075 | Uji kamera depan/belakang dan flash | Mode berubah atau pesan jelas | Manual |

## 7. Perintah otomasi

```bash
flutter pub get
flutter analyze
flutter test
flutter test integration_test/app_smoke_test.dart
```

Di Windows:

```powershell
cd android
.\gradlew.bat connectedDebugAndroidTest
```

Smoke test Espresso berada di:

```text
android/app/src/androidTest/kotlin/com/example/sera_z/MainActivityTest.kt
```

Integration test Flutter berada di:

```text
integration_test/app_smoke_test.dart
```

## 8. Status dan penghambat

| Item | Status |
|---|---|
| Espresso smoke test | Ditambahkan |
| Integration test boot | Ditambahkan |
| QA plan lama | Diarsipkan sebagai `qa-plan.old.md` |
| Admin master data | Diblokir PR #36 |
| Model 8 kelas | Sudah di `dev`, perlu uji perangkat |
| Pemetaan 16 warna aplikasi | Belum terintegrasi penuh |
| Uji akun A/B | Belum dijalankan formal |

## 9. Bukti yang harus dikumpulkan

1. Log `flutter analyze`.
2. Log `flutter test`.
3. Log `connectedDebugAndroidTest`.
4. Log integration test.
5. Screenshot layar utama dan kasus gagal.
6. Catatan perangkat dan versi Android.
7. Daftar bug dengan langkah reproduksi.
8. Tabel hasil test case.

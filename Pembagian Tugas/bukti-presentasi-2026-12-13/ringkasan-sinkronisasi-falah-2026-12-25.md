# Ringkasan Sinkronisasi TS/TC Sera-Z terhadap Hasil Uji Ahmad Falah

Tanggal sinkronisasi: 25 Desember 2026 (workbook versi 1.2)

Sumber:
- Laporan uji fungsional: `Pembagian Tugas/hasil-uji-fungsional.md` versi 1.0, 12 Desember 2026.
- Rencana uji: `Pembagian Tugas/qa-plan.md` versi 1.0.
- Workbook acuan: `Pembagian Tugas/bukti-presentasi-2026-12-13/TC-TS-Sera-Z.xlsx` (versi 1.1).
- Commit Falah dan PR perbaikan di repo `D:\Kuliah\Semester5\PBL-tflite-ui`.
- Workbook hasil: `C:\Users\Bisma\AppData\Local\Temp\opencode\qa-falah\TC-TS-Sera-Z.xlsx`.

## 1. Ringkasan commit Falah dan konteks build

| Commit | PR | Tanggal | Isi |
|---|---|---|---|
| `6a89321` | #79 | 9 Nov 2026 | Uji black-box tahap 1 di emulator Android 17: 34 kasus, 2 lulus, 1 gagal, 24 terblokir login Google, 7 butuh perangkat fisik; 4 bug. |
| `dcf792e` | #79 | 12 Des 2026 | Uji ulang 34 kasus qa-plan di Samsung Galaxy A26 (SM-A266B), Android 17, build dev `0c49028` (PR #73): 25 lulus, 5 gagal, 4 belum. Tujuh kasus tambahan TX: 5 lulus, 1 gagal, 1 belum. Mencatat 11 bug dan mengganti tangkapan layar dengan hasil ponsel. |
| `1c5874c` | #80 | 12 Des 2026 | Perbaikan BUG-02: splash memeriksa sesi lebih dulu dan onboarding disimpan sekali (`onboarding_state.dart`). Test `onboarding_state_test.dart`. |
| `6e68eb7` | #81 | 12 Des 2026 | Perbaikan BUG-04: controller dialog Edit Profil dan Edit outfit dipindah ke widget dialog. Test `profile_actions_test.dart` untuk Edit Profil (Batal/Simpan); belum ada test widget khusus Edit outfit. |
| `6905768` | #82 | 12 Des 2026 | Perbaikan BUG-01: cek koneksi sebelum dan sesudah Google Sign-In, pesan "Tidak ada koneksi internet." (`network_check.dart`). Test `login_offline_test.dart`. |
| `48c6ad3` | #83 | 12 Des 2026 | Perbaikan BUG-11: menambah `firestore.rules`, `firebase.json`, `.firebaserc`; pengguna boleh menghapus `users/{uid}` dan `profiles/{uid}` miliknya. Rules baru berlaku setelah `firebase deploy --only firestore:rules`; belum ada bukti deploy. |
| `0dc93f0` | #84 | 10 Des 2026 | Script evaluasi `ml/scripts/15_eval_pencocokan_jenis.py` untuk model aplikasi 8 kelas; mendukung bukti TS-12, bukan perbaikan alur aplikasi. |

Catatan konteks:
- Keempat commit perbaikan (`1c5874c`, `6e68eb7`, `6905768`, `48c6ad3`) bercabang dari build `0c49028` dan digabung ke `dev` pada 13 Desember 2026, setelah laporan uji 12 Desember.
- PR #86 (commit `0e511df`, penulis Bisminee, bukan Falah) menghapus menu Admin Panel (BUG-03) dan menambah test `profile_actions_test.dart`; digabung setelah build `0c49028`.
- PR #78 (commit `ddf3bce`, penulis Abimmmm) memperbaiki BUG-07 (karakter `Â·`) dan menambah test `clothing_grid_card_test.dart`; juga digabung setelah build `0c49028`.
- Build `0c49028` (8 Desember 2026, PR #73) memakai 201 test. Paket bukti APK 2019 memakai `dev` `51cc7bc`/APK commit `3d08182` di SM-A325F Android 13 dengan 213 test; source `dev` setelah PR #89 memiliki 215 test.
- Hasil Falah adalah bukti langsung untuk build `0c49028`, bukan bukti ulang untuk APK 2019 atau `dev` terbaru.

## 2. Pemetaan TC lama (qa-plan 1.0) ke TC baru di workbook

Keterangan kategori bukti:
- **Langsung**: diuji Falah di build `0c49028`, hasil lulus/gagal tercatat di laporan.
- **Otomatis/evaluasi**: bukti test Flutter, widget test, atau evaluasi ML; bukan uji perangkat.
- **Belum**: belum dijalankan, terblokir, atau belum ada bukti.

| TC lama | Hasil Falah (build 0c49028) | TC baru di workbook | Status baru | Kategori bukti |
|---|---|---|---|---|
| TC-01 | Lulus | TC-01-01 | Lulus | Langsung (build lama) |
| TC-02 | Lulus | TC-01-02 | Lulus | Langsung (build lama) |
| TC-03 | Gagal (BUG-01) | TC-01-03 | Gagal | Langsung; fix PR #82 belum diverifikasi ulang |
| TC-04 | Gagal (BUG-02) | TC-01-04, TC-02-03, TC-02-04 | Gagal | Langsung; fix PR #80 belum diverifikasi ulang |
| TC-05 | Lulus | TC-01-05, TC-07-08 | Lulus | Langsung (build lama) |
| TC-06 | Gagal (BUG-11) | TC-07-05, TC-13-04 | Gagal; Belum | Langsung; fix PR #83 (rules) belum deploy/verifikasi |
| TC-07 | Lulus | TC-07-06 | Lulus | Langsung (build lama) |
| TC-08 | Lulus (tambah via foto/galeri, koreksi jenis/warna) | TC-04-01, TC-03-03, TC-03-08, TC-03-09, TC-03-10 | Lulus | Langsung (build lama); juga memunculkan BUG-08 mode tanpa akun di TC-01-08 (Gagal) |
| TC-09 | Lulus | TC-04-02 | Lulus | Langsung (build lama); BUG-06/07 dicatat |
| TC-10 | Lulus | TC-04-03 | Lulus | Langsung (build lama) |
| TC-11 | Lulus | TC-04-06 | Lulus | Langsung (build lama) |
| TC-12 | Lulus | TC-04-07 | Lulus | Langsung (build lama) |
| TC-13 | Lulus | TC-04-08 | Lulus | Langsung (build lama); BUG-09 dicatat |
| TC-14 | Lulus | TC-09-01 | Lulus | Langsung (build lama); BUG-05 dicatat |
| TC-15 | Lulus | TC-03-01 | Lulus | Langsung (build lama) |
| TC-16 | Lulus | TC-03-02 | Lulus | Langsung (build lama) |
| TC-17 | Gagal (keterbatasan model; ambang <70% bekerja) | TC-03-05, TC-03-07 | Lulus; Gagal | Langsung (build lama); TC-03-07 gagal model, TC-03-05 lulus |
| TC-18 | Lulus (peringatan 76%, jenis salah) | TC-03-06 | Lulus | Langsung (build lama) |
| TC-19 | Lulus | TC-09-02 | Lulus | Langsung (build lama) |
| TC-20 | Lulus | TC-05-01 | Lulus | Langsung (build lama) |
| TC-21 | Lulus | TC-05-02 | Lulus | Langsung (build lama); isi alasan bisa salah karena BUG-06 |
| TC-22 | Lulus | TC-05-03 | Lulus | Langsung (build lama) |
| TC-23 | Lulus | TC-05-04 | Lulus | Langsung (build lama) |
| TC-24 | Lulus | TC-05-05 | Lulus | Langsung (build lama) |
| TC-25 | Lulus | TC-05-06 | Lulus | Langsung (build lama) |
| TC-26 | Lulus | TC-07-01 | Lulus | Langsung (build lama) |
| TC-27 | Gagal (BUG-04; BUG-10) | TC-07-02, TC-07-03 | Gagal | Langsung; fix PR #81 belum diverifikasi ulang; BUG-10 belum diperbaiki |
| TC-28 | Belum (halaman Admin belum ada) | TC-07-04 | Lulus | Otomatis (test PR #86); fitur admin master data tetap belum ada/tidak teruji |
| TC-29 | Belum (rute admin belum ada; menu tampil untuk semua) | TC-07-04 | Lulus | Otomatis (test PR #86); skenario akses admin ditolak belum dapat diuji |
| TC-30 | Lulus (5 foto <2 detik di build debug) | Tidak ada TC baru khusus | - | Bukti laporan lama; belum diuji ulang di APK 2019 |
| TC-31 | Lulus (model 6,18 MB) | TC-10-04 | Lulus | Otomatis/aset; ukuran juga tercatat di laporan |
| TC-32 | Belum (baru 1 perangkat) | TS-08 (TC-08-01..TC-08-06) | TS-08 Sebagian | Belum untuk 3 perangkat; TC-08-04/05 lulus dari bukti lain |
| TC-33 | Lulus | TC-08-04 | Lulus | Langsung (build lama) |
| TC-34 | Belum (sebagian, sisa 182 MB) | TC-09-06 | Belum | Langsung sebagian; pesan penyimpanan penuh belum diuji |
| TX-01 | Lulus | TC-02-01 | Lulus | Langsung (build lama) |
| TX-02 | Lulus | TC-02-02 | Lulus | Langsung (build lama) |
| TX-03 | Lulus (layar Buat Akun) | Tidak ada TC baru khusus | - | Bukti laporan lama; screenshot `tx-01-03-onboarding-buat-akun.png` |
| TX-04 | Lulus | TC-01-06, TC-07-08 | Lulus | Langsung (build lama); sebagian dicek lewat kode dan TC-05 |
| TX-05 | Lulus (deteksi dan simpan offline) | TC-03-10 | Lulus | Langsung (bagian simpan offline); tidak ada TC khusus deteksi offline |
| TX-06 | Gagal (BUG-04) | TC-05-07, TC-05-08 | Gagal; Belum dijalankan | Langsung; fix PR #81 belum diverifikasi ulang; menu hanya terlihat sebagian |
| TX-07 | Belum (butuh data lama sebelum login) | Tidak ada TC baru khusus | - | TC-11-03 terkait migrasi/owner_uid, tetapi bukan skenario data lama sebelum klaim |

TC workbook yang tidak punya padanan langsung di 34 TC + 7 TX lama: TC-01-07, TC-01-08 (BUG-08), TC-02-05, TC-03-11, TC-03-12, TC-04-04, TC-04-05, TC-04-09, TC-04-10, TC-05-08 sampai TC-05-10, seluruh TS-06 (TC-06-01 sampai TC-06-07), TC-07-07, TC-08-01 sampai TC-08-03 dan TC-08-05 sampai TC-08-06, TC-09-03 sampai TC-09-05, TS-10, TS-11, TS-12, dan TS-13.

## 3. Jumlah status sebelum dan sesudah sinkronisasi

### Status TC (94 TC, ID tidak berubah)

| Status | Sebelum (versi 1.1) | Sesudah (versi 1.2) |
|---|---:|---:|
| Lulus | 16 | 51 |
| Gagal | 0 | 10 |
| Belum dijalankan | 70 | 24 |
| Belum | 7 | 8 |
| Tidak berlaku | 1 | 1 |
| Total | 94 | 94 |

### Status TS (13 TS, dihitung dari TC)

| Status | Sebelum | Sesudah |
|---|---:|---:|
| Lulus | 0 | 0 |
| Sebagian | 4 | 11 |
| Belum | 9 | 2 |
| Tidak berlaku | 0 | 0 |
| Total | 13 | 13 |

Aturan hitung status TS yang dipakai: TC berstatus Tidak berlaku diabaikan; TS Lulus bila semua TC yang berlaku Lulus; TS Tidak berlaku bila semua TC Tidak berlaku; TS Sebagian bila ada minimal satu TC Lulus tetapi belum semua; selain itu Belum.

Status TS sesudah: TS-01 sampai TS-05, TS-07 sampai TS-12 = Sebagian; TS-06 dan TS-13 = Belum.

## 4. Daftar bug dan status perbaikan PR

| Bug | Ringkasan | TC terkait | Tingkat | Status perbaikan | Bukti otomatis | Verifikasi ulang perangkat |
|---|---|---|---|---|---|---|
| BUG-01 | Tidak ada pesan saat login tanpa internet | TC-01-03 | Sedang | PR #82, commit `6905768` | `test/login_offline_test.dart` | Belum |
| BUG-02 | Onboarding tampil setiap kali aplikasi dibuka | TC-01-04, TC-02-03, TC-02-04 | Tinggi | PR #80, commit `1c5874c` | `test/onboarding_state_test.dart` | Belum |
| BUG-03 | Menu Admin Panel tampil untuk semua pengguna | TC-07-04 (lama TC-28/29) | Rendah | PR #86, commit `0e511df` (bukan commit Falah) | `test/profile_actions_test.dart` | Belum ada screenshot perangkat |
| BUG-04 | Layar merah setelah dialog edit ditutup | TC-07-02, TC-07-03, TC-05-07 | Tinggi | PR #81, commit `6e68eb7` | `test/profile_actions_test.dart` hanya untuk Edit Profil (Batal/Simpan), belum khusus Edit outfit | Belum; perlu cek build rilis |
| BUG-05 | Izin kamera diminta lagi setelah ditolak | TC-09-01 | Sedang | Belum ada perbaikan di dev | - | Belum |
| BUG-06 | Warna pakaian terbaca dari latar belakang | TC-04-02, TC-05-02, TC-03-09 | Sedang | Belum ada perbaikan di dev | - | Belum |
| BUG-07 | Karakter rusak `Â·` di kartu lemari | TC-04-02 | Rendah | PR #78, commit `ddf3bce` (bukan commit Falah) | `test/clothing_grid_card_test.dart` | Belum |
| BUG-08 | Mode tanpa akun tidak bisa menyimpan pakaian; teks login tidak sesuai | TC-01-08 | Rendah | Belum ada perbaikan di dev | - | Belum |
| BUG-09 | Pesan lemari kosong menyebut tombol `+` yang tidak ada | TC-04-08 | Rendah | Belum ada perbaikan di dev | - | Belum |
| BUG-10 | Nilai dan panah menu Profil tidak rata kanan | TC-07-02 | Rendah | Belum ada perbaikan di dev | - | Belum |
| BUG-11 | Hapus akun ditolak Firestore (permission-denied) | TC-07-05, TC-13-04 | Tinggi | PR #83, commit `48c6ad3` menambah rules di repo | Belum ada test perangkat | Belum; rules belum di-deploy/diverifikasi |

Ringkasan: 6 bug punya perubahan di repo (BUG-01, BUG-02, BUG-03, BUG-04, BUG-07, BUG-11), tetapi belum ada yang diverifikasi ulang di perangkat setelah build `0c49028`. BUG-11 masih menunggu deploy rules. Lima bug belum punya perbaikan di dev: BUG-05, BUG-06, BUG-08, BUG-09, BUG-10.

## 5. Celah bukti

1. **Build berbeda**: 51 TC Lulus sebagian besar berasal dari build `0c49028` (12 Des 2026, 201 test) atau dari test otomatis/evaluasi paket APK 2019. Belum ada uji ulang alur perangkat di APK 2019 (`dev` `51cc7bc`, 213 test) atau `dev` terbaru (215 test).
2. **Perbaikan belum diverifikasi ulang**: 8 TC Gagal sudah punya PR perbaikan (BUG-01, BUG-02, BUG-04, BUG-11) tetapi belum diuji ulang di perangkat. Dua TC Gagal belum punya perbaikan: TC-01-08 (BUG-08) dan TC-03-07 (keterbatasan model).
3. **Firebase dan preferensi**: TS-06 (7 TC) belum dijalankan; belum ada bukti Firestore Console bahwa rules sudah di-deploy, `users/{uid}`/`profiles/{uid}` dibuat, preferensi terunggah, atau notifikasi offline muncul. Akun demo memiliki 0 outfit sehingga preferensi kosong.
4. **Keamanan**: TS-13 (4 TC) belum dijalankan; belum ada bukti deploy rules, uji lintas uid, pemeriksaan traffic/Console, atau audit rahasia repo menyeluruh.
5. **Kompatibilitas perangkat**: baru satu perangkat fisik yang menjalankan alur lengkap (Samsung Galaxy A26, Android 17). APK 2019 terpasang di SM-A325F Android 13 tetapi alur utama belum dicatat. Target 3 perangkat dan lebar 390/768/1024 px belum dipenuhi; TC-08-05 hanya bukti widget test 320 px.
6. **Penyimpanan dan backup**: TC-09-06 (TC-34 lama) baru sebagian (sisa 182 MB, belum ada pesan error penuh); TC-11-05 backup/restore belum diuji; TC-09-03 gambar rusak, TC-09-04 database korup, TC-09-05 Firestore offline/permission-denied, TC-04-10 foto hilang belum diuji.
7. **Fitur yang belum diuji di perangkat**: TC-04-04 detail item, TC-04-05 edit atribut pakaian, TC-04-09 scope data per akun manual, TC-05-08 menu tekan lama lengkap, TC-05-09 hapus outfit, TC-05-10 filter formalitas, TC-03-11 EXIF portrait, TC-02-05 onboarding setelah logout, TC-01-07 ganti akun, dan TC-08-06 alur utama Android 13.
8. **Fitur yang belum ada**: halaman Admin master data (TC-28/TC-29 lama) belum dibuat; PR #86 hanya menghapus menu Admin Panel. TC-07-04 membuktikan menu tidak ada, bukan fitur admin berjalan.
9. **Kasus lama tanpa TC baru khusus**: TC-30 latensi inferensi, TX-03 layar Buat Akun, TX-07 data lama sebelum klaim akun. Bukti TC-30 dan TX-03 hanya dari laporan lama; TX-07 belum diuji.
10. **Keterbatasan model dan warna**: uji 6 foto contoh di perangkat menunjukkan meja dikenali Atasan 100%, rok merah menjadi Terusan/Aksesori, kaos formalitas Formal, dan warna celana jeans biru terbaca Putih (BUG-06). Akurasi 87,43 persen adalah test katalog 2.713 foto, bukan field test. Belum ada kelas `bukan pakaian` dan belum ada koreksi jenis manual di layar "Pakaian tidak terdeteksi".
11. **Bukti visual**: screenshot profil terbaru untuk BUG-03 belum ada; beberapa TC hanya punya catatan laporan tanpa tangkapan layar khusus (misalnya TC-01, TC-02, TC-05, TC-10, TC-11, TC-12, TC-16, TC-20, TC-21); test widget bukan bukti perangkat.

## 6. Rekomendasi langkah berikut

1. Build APK debug baru dari `dev` terbaru setelah PR #78, #80-#83, #86, #88, dan #89; catat commit dan nomor build di laporan.
2. Deploy `firestore.rules` (`firebase deploy --only firestore:rules`), ambil bukti Console, lalu uji ulang TC-07-05, TC-13-02, dan TC-13-04 dengan dua akun.
3. Uji ulang di perangkat TC yang Gagal dan sudah diperbaiki: TC-01-03 (PR #82), TC-01-04/TC-02-03/TC-02-04 (PR #80), TC-05-07/TC-07-02/TC-07-03 (PR #81, termasuk Edit outfit dan build rilis), TC-07-05 (PR #83), serta TC-01-08 (BUG-08) dan TC-03-07 (model).
4. Ambil screenshot dan bukti perangkat untuk perbaikan BUG-03 dan BUG-07; ubah status TC dari Gagal ke Lulus hanya setelah bukti ulang tersedia.
5. Perbaiki bug terbuka: BUG-05 dan BUG-06 (sedang), lalu BUG-08, BUG-09, BUG-10 (rendah).
6. Lengkapi bukti TS-06 dan TS-13: screenshot Firestore Console, bukti deploy rules, uji notifikasi offline, uji lintas uid, dan audit rahasia repo.
7. Jalankan TC yang belum dijalankan (24 TC) dan selesaikan TC berstatus Belum (8 TC): backup/restore, penyimpanan penuh di ponsel khusus uji, detail/edit item, hapus/filter outfit, EXIF portrait, lebar 390/768/1024 px, dan alur utama Android 13/dua perangkat tambahan.
8. Perbarui `Pembagian Tugas/hasil-uji-fungsional.md` ke versi berikutnya dengan status build 2019/terbaru dan status perbaikan tiap bug; tambahkan TC baru untuk TC-30 latensi, TX-03 layar Buat Akun, dan TX-07 data lama sebelum klaim akun bila tetap ingin dicakup.
9. Jaga batas klaim: 51 TC Lulus adalah bukti build `0c49028`/otomatis/evaluasi, bukan status final APK 2019 atau `dev` terbaru; jangan menyebut semua kasus sudah lulus.

## 7. Verifikasi workbook

Workbook hasil telah dibuka ulang dengan openpyxl dan diverifikasi:
- Nama dan urutan sheet utuh: Petunjuk, TS, TC, Matriks, Bukti, Riwayat.
- Ukuran sheet: Petunjuk 17x2, TS 16x10, TC 97x15 (94 TC, ID sama semua), Matriks 22x9, Bukti 17x6, Riwayat 6x4 (baris 1.2 ditambahkan).
- 82 formula Matriks identik dengan workbook sumber dan tidak ada formula rusak.
- Data validation status TC dan conditional formatting utuh; merged cell, freeze panes, auto filter, dan lebar kolom utuh.
- Status TS dihitung ulang dari status TC dan konsisten; kolom Jumlah TC sesuai jumlah TC tiap TS.
- Riwayat mencatat versi 1.2 tanggal 2026-12-25.

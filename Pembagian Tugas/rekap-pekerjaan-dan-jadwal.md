# Rekap Pekerjaan dan Jadwal Sera-Z

Disusun: 14 Desember 2026

Sumber:

```text
origin/dev  : 6ba86a7
PR merged   : 79
PR terbuka  : 0
main        : 216abda
```

Dokumen ini merangkum pekerjaan dari `Pembagian Tugas/`, `ai-context/`, dan
PR yang sudah merged. Dokumen jadwal di `dev` berhenti di minggu 13, logbook
minggu 9-10 kosong, dan belum ada dokumen minggu 14.

---

## 1. Pembagian Role Awal

Role awal tercatat di logbook proyek:

| Anggota | Role awal |
|---|---|
| Bisma Adhiaksa | Project Manager dan QA |
| Abim Mustawa | Mobile Developer |
| Ahmad Falahi | Machine Learning Engineer |
| Faatihurrizki Prasojo | Machine Learning Engineer |
| Izza Dhafira Fanani | Sekretaris dan Dokumentator |

Catatan penting:

- Role ini tidak bertahan secara kaku.
- Dokumen `pembagian-tugas.md` menyatakan semua tugas terbuka untuk siapa pun.
- Pekerjaan aktual banyak berpindah lintas role.
- Bisma mengerjakan 41 dari 79 PR, termasuk mobile, ML, QA, dan dokumentasi.
- Admin Master Data yang awalnya untuk Izza akhirnya dibatalkan dan Admin Panel
  dihapus dari aplikasi.

---

## 2. Pembagian Tugas

### 2.1 Pembagian tugas per anggota

Pembagian ini adalah penugasan sementara dari dokumen minggu 11 dan 13, bukan
kepemilikan permanen.

| Anggota | Tugas yang pernah diberikan | Target utama |
|---|---|---|
| Bisma Adhiaksa | Fondasi aplikasi, auth, palet warna, fallback rekomendasi, revisi alur mobile, TFLite 8 kelas, preferensi, dokumen, bukti, merge | Integrasi dan QA |
| Abim Mustawa | Home, outfit, profil, kamera, model v3, pipeline HF, style baseline, perbaikan UI | Mobile dan model |
| Ahmad Falahi | Tab Detail, Model 3, dataset aksesoris, MLP, uji fungsional, perbaikan bug | ML dan QA |
| Faatihurrizki Prasojo | SQLite/TFLite, riwayat, ranking, DAO test, koreksi warna, model YOLO 8 kelas | Data dan integrasi |
| Izza Dhafira Fanani | Unit test, dokumentasi ML, CRUD lemari, thumbnail, Admin, warna LCh | Test dan dokumentasi |

### 2.2 Matriks 16 minggu akademik

Penomoran yang benar adalah **16 minggu akademik**. Timeline lama hanya
menampilkan 10 minggu karena memakai penomoran minggu proyek 1-10, yang setara
dengan minggu akademik 6-15.

| Minggu akademik | Tanggal | Minggu proyek | Fokus rencana | Status realisasi |
|---:|---|---:|---|---|
| 1 | 24 - 30 Agustus | - | Belum ada pekerjaan proyek | Pra-proyek |
| 2 | 31 Agustus - 6 September | - | Belum ada pekerjaan proyek | Pra-proyek |
| 3 | 7 - 13 September | - | Belum ada pekerjaan proyek | Pra-proyek |
| 4 | 14 - 20 September | - | Belum ada pekerjaan proyek | Pra-proyek |
| 5 | 21 - 27 September | - | Belum ada pekerjaan proyek | Pra-proyek |
| 6 | 28 September - 4 Oktober | 1 | Fondasi aplikasi, navigasi, state, kamera | Selesai |
| 7 | 5 - 11 Oktober | 2 | Aturan harmoni warna | Selesai |
| 8 | 12 - 18 Oktober | 3 | Pipeline Model 1, kualitas UI, lisensi dataset | Selesai, PR sempat tertahan |
| 9 | 19 - 25 Oktober | 4 | Laporan Milestone 1 | Laporan selesai, tidak ada commit kode |
| 10 | 26 Oktober - 1 November | 5 | Dataset, latihan model, auth | Selesai, ekspor TFLite gagal |
| 11 | 2 - 8 November | 6 | Integrasi SQLite dan TFLite | Selesai sebagian |
| 12 | 9 - 15 November | 7 | Penutupan PR, fitur, QA awal | Selesai sebagian |
| 13 | 16 - 22 November | 8 | QA fungsional, laporan Milestone 2 | Rencana, realisasi berlanjut |
| 14 | 23 - 29 November | 9 | QA lanjutan | Logbook kosong |
| 15 | 30 November - 6 Desember | 10 | Freeze, build, demo | Pekerjaan masih berjalan setelah tanggal ini |
| 16 | 7 - 13 Desember | 11 | Penutupan, PR akhir, merge dev ke main | Selesai |

Sumber kebingungan:

- `timeline.md` menyebut 10 minggu karena memakai minggu proyek 1-10.
- `pembagian-tugas-minggu-5.md` juga memakai minggu proyek, sehingga periodenya
  27 Oktober - 1 November (minggu akademik 10).
- `jobdesk-per-anggota.md` berjudul minggu 11 dan `pembagian-tugas-minggu-13.md`
  memakai minggu akademik.
- Akibatnya minggu akademik 1-5 dan minggu 16 tidak masuk timeline lama.
- `logbook` mencatat sendiri bahwa minggu 6 proyek = minggu 11 akademik.

Milestone:

| Milestone | Target | Kenyataan |
|---|---|---|
| CP-1 Proposal | 2 Okt 2026 | Selesai |
| CP-2 Milestone 1 | 24 Okt 2026 | Laporan selesai, ML menyusul |
| CP-3 Milestone 2 | 27 Nov 2026 | Integrasi dan QA masih berjalan |
| CP-4 Final | 4 Des 2026 | Main merged 13 Des 2026 |

### 2.3 Jadwal minggu 13

Minggu 13 adalah jadwal detail terakhir yang ada di `dev`.

| Anggota | Fokus minggu 13 | Beban |
|---|---|---:|
| Bisma | Dataset T1, ekspor TFLite, validasi, uji perangkat, logbook | 4,5 ho |
| Abim | Perbaikan model v3, rebase pipeline HF, uji TFLite | 3,0 ho |
| Ahmad | Dataset kombinasi warna, uji black-box, rekap bug | 4,0 ho |
| Pras | Foto lapangan, uji performa | 3,0 ho |
| Izza | Admin master data, test warna, dokumentasi | 3,5 ho |

Beban minggu 13: **18,0 ho**.

### 2.4 Perubahan besar dataset

| Tahap | Dataset dan kelas | Hasil |
|---|---|---|
| Awal | 3 dataset, 9 kelas | 33.667 gambar setelah dedup; test 5.051; akurasi 94,34 persen |
| Percobaan | 10 kelas dengan `other` | PR #32 closed; TFLite hanya benar 3 dari 270 foto |
| Arahan dosen | Satu dataset untuk klasifikasi, warna dipisah | Dataset dan bentuk kelas harus diputuskan ulang |
| Akhir | Fashion Product Images, 8 kelas | 44.419 valid; 41.488 mapped; 18.081 balanced; test 2.713; akurasi 87,43 persen |
| Warna | 16 keluarga internal ke 14 warna tabel ML | PR #75, #76, #87, #89 |

Dampak:

- Angka 94,34 persen tidak berlaku untuk model 8 kelas.
- Angka yang berlaku untuk model sekarang adalah 87,43 persen pada test katalog.
- Field test 8 kelas belum ada.

### 2.5 Perubahan sistem kerja

Ada tiga model pembagian yang muncul:

1. **Jobdesk per anggota**
   - setiap anggota mendapat daftar tugas dan estimasi jam;
   - contoh minggu 11: Bisma 7,5; Izza 6,5; Pras 5,5; Ahmad 5,5; Abim 4,5 ho.

2. **Kolam tugas terbuka**
   - `pembagian-tugas.md` menyatakan tidak ada jobdesk khusus milik satu orang;
   - siapa pun boleh mengambil tugas yang prasyaratnya selesai;
   - maksimal dua tugas aktif per orang.

3. **PIC mingguan**
   - minggu 13 kembali menetapkan PIC, beban, dan target harian;
   - tugas yang tidak punya PIC akhirnya tidak dikerjakan.

Perubahan ini menimbulkan:

- kepemilikan tugas yang tidak konsisten;
- tugas tanpa PIC;
- pekerjaan yang berpindah orang;
- dokumen yang tidak sinkron dengan PR.

---

## 3. Tugas Selesai

### 3.1 Bisma Adhiaksa

| Pekerjaan | Bukti |
|---|---|
| Fondasi aplikasi dan UI awal | PR #1, #4 |
| Aturan harmoni warna | PR #2 |
| Dataset dan evaluasi Model 1 | PR #6, #7 |
| Login Google, profil, sesi, logout, hapus akun | PR #8-#12 |
| Fallback rekomendasi dan UI auth | PR #15, #16 |
| Profil Google dan palet warna | PR #17, #18 |
| Galeri, crop, Photo Picker | PR #20, #21, #24 |
| Revisi alur mobile dan rekomendasi per piece | PR #59 |
| Threshold 70 persen | PR #61 |
| Data lokal per akun dan preferensi | PR #62 |
| Warna 16 keluarga dan LCh | PR #54, #56 |
| TFLite 8 kelas dan aksi deteksi | PR #70 |
| Perbaikan jenis dobel dan startup | PR #71, #72 |
| Sinkronisasi preferensi | PR #85 |
| Hapus Admin Panel | PR #86 |
| Hapus panduan Cara membaca | PR #88 |
| Perbaikan formalitas 16 ke 14 | PR #89 |
| README download APK | PR #90 |
| Merge dev ke main | PR #91 |

### 3.2 Abim Mustawa

| Pekerjaan | Bukti |
|---|---|
| Simpan outfit, daftar outfit, pencarian lemari | PR #25 |
| Profil auth | PR #26 |
| Home dan foto outfit | PR #27 |
| Perbaikan overflow | PR #28 |
| Ikon aplikasi | PR #29 |
| Pesan error kamera | PR #64 |
| Dokumen style M6.5a | PR #65 |
| Perbaikan chip deteksi | PR #66 |
| Edit profil dan aksi outfit | PR #73 |
| Pemisah kartu lemari dan panduan kamera | PR #78 |
| Perbaikan style 16 ke 14 dan baseline | PR #87 |

### 3.3 Ahmad Falahi

| Pekerjaan | Bukti |
|---|---|
| Tab Detail data nyata | PR #19 |
| Evaluasi Model 3 | PR #22 |
| Riset dataset aksesoris | PR #23 |
| MLP skor outfit Polyvore | PR #77 |
| Uji fungsional black-box | PR #79 |
| Perbaikan onboarding dan login offline | PR #80, #82 |
| Perbaikan layar merah dialog | PR #81 |
| Rules hapus akun | PR #83 |
| Script evaluasi pencocokan jenis | PR #84 |

### 3.4 Faatihurrizki Prasojo

| Pekerjaan | Bukti |
|---|---|
| Integrasi SQLite dan TFLite | PR #13 |
| Riwayat rekomendasi | PR #37 |
| Ranking dan explainability | PR #38 |
| Unit test DAO | PR #39 |
| Koreksi style dan warna dominan | PR #67 |
| Model YOLO 8 kelas | PR #69 |

### 3.5 Izza Dhafira Fanani

| Pekerjaan | Bukti |
|---|---|
| Unit test model Garment | PR #41 |
| Dokumentasi alur ML engine | PR #42 |
| Test palet warna | PR #43 |
| Dokumentasi metode ML | PR #44 |
| CRUD lemari | PR #45 |
| Thumbnail dan placeholder | PR #46 |
| Test harmoni dan outfit engine | PR #52 |
| Test color palette dan extractor | PR #53 |
| Test classifier | PR #55 |
| Validasi warna 16 ke 14 | PR #75 |
| Integrasi kalibrasi LCh | PR #76 |

### 3.6 Hasil QA umum

| Item | Status |
|---|---|
| `flutter analyze` | Bersih |
| `flutter test` | 215 test di dev setelah PR #89 |
| APK 2019 | Terpasang dan pernah diuji di SM-A325F |
| Database APK | v7; integrity ok; foreign key bersih |
| Model 8 kelas katalog | 87,43 persen accuracy; macro F1 79,65; top-3 98,12 |
| Admin Panel | Dihapus |
| Panduan Cara membaca | Dihapus |
| PR terbuka | 0 |

---

## 4. Tugas Tertunda

Tugas tertunda adalah pekerjaan yang akhirnya selesai, tetapi melewati target.

| Pekerjaan | Target awal | Realisasi | Penyebab |
|---|---|---|---|
| Ekspor TFLite final | Minggu 6-7 | PR #69/#70, Desember | Ekspor Windows gagal; layout input berubah |
| Pemasangan model 8 kelas | Minggu 7 | Desember | Perpindahan 9/10/8 kelas |
| Uji fungsional black-box | Minggu 8-9 | PR #79, 13 Des | Build berubah dan bug masih diperbaiki |
| Validasi warna LCh | Minggu 13 | PR #75/#76, 13 Des | Data dan mapping 16 ke 14 |
| Style dan formalitas 16 ke 14 | Setelah warna | PR #87/#89, 13 Des | Lookup tabel hanya 14 warna |
| Dokumentasi status | Minggu 8-10 | Masih 23 Nov | Logbook minggu 9-10 kosong |
| Laporan/merge final | CP-4 4 Des | Main merged 13 Des | Pekerjaan masih berjalan |

Dampak keterlambatan:

- jadwal 10 minggu tidak selesai tepat waktu;
- QA dilakukan setelah banyak perubahan;
- laporan harus menyesuaikan angka model baru;
- beberapa klaim lama tidak berlaku lagi.

---

## 5. Tugas Tidak Selesai

| Pekerjaan | Penanggung di dokumen | Status |
|---|---|---|
| Field test 8 kelas | Pras | Belum ada foto lapangan |
| K-Means di Dart | Tidak ada PIC | Belum diimplementasikan |
| Segmenter pakaian | Tidak ada PIC | Belum ada model dan integrasi |
| MLP di aplikasi | Tidak ada PIC | Hanya notebook, tidak dipakai |
| Admin Master Data | Izza | PR #36 closed; Admin Panel dihapus |
| Model 10 kelas dan `other` | Abim | PR #31/#32 closed; model tidak valid |
| Database v9 multi-item | Tidak ada PIC | Hanya branch lokal, bukan APK |
| Uji Firestore nyata | Tidak ada PIC | Belum ada bukti Console |
| Offline notification | Tidak ada PIC | Unit test ada, uji perangkat belum |
| Latensi formal | Abim | Belum diukur |
| Uji tiga perangkat | Bisma | Baru satu perangkat |
| Backup/restore data | Tidak ada PIC | Belum diuji |
| Uji black-box build 2019 | Ahmad | Hasil lama 25/34; belum dijalankan ulang |

Catatan:

- PR #30, #31, #32, dan #36 sudah closed, bukan merged.
- `flutter test` lulus bukan bukti semua alur manual selesai.
- Angka 94,34 persen tetap milik model 9 kelas lama.

---

## 6. Kendala per Anak (Dikosongi)

Diisi oleh masing-masing anggota. Jangan diisi oleh PM.

| Anggota | Kendala | Dampak | Rencana perbaikan | Tanggal diisi |
|---|---|---|---|---|
| Bisma Adhiaksa |  |  |  |  |
| Abim Mustawa |  |  |  |  |
| Ahmad Falahi |  |  |  |  |
| Faatihurrizki Prasojo |  |  |  |  |
| Izza Dhafira Fanani |  |  |  |  |

---

## Ringkasan Akhir

```text
Selesai:
- fondasi aplikasi
- autentikasi
- lemari dan outfit
- integrasi TFLite
- model 8 kelas
- rekomendasi dan riwayat
- preferensi lokal
- perbaikan warna dan formalitas
- dokumentasi dan merge ke main

Tertunda:
- model final
- QA black-box
- validasi warna
- dokumentasi status
- merge final

Tidak selesai:
- field test
- KMeans Dart
- segmenter
- MLP mobile
- Admin Panel
- database v9 di APK
- uji offline perangkat
- uji tiga perangkat
```

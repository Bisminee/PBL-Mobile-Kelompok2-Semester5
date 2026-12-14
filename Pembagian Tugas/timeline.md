# Sera-Z — Timeline Proyek (16 Minggu Akademik)

Periode: **24 Agustus 2026 – 13 Desember 2026**

Diperbarui: **14 Desember 2026**

Dokumen ini memakai **minggu akademik 1–16**. Project Sera-Z mulai menghasilkan
commit pada minggu akademik 4. Tiga minggu pertama tidak memiliki commit proyek.
Kolom "minggu proyek" hanya dipakai agar dokumen lama tetap bisa dibaca.

## 1. Cara membaca penomoran

| Istilah | Arti |
|---|---|
| Minggu akademik | Penomoran 1–16 sesuai kalender perkuliahan |
| Minggu proyek | Penomoran lama 1–10 yang dipakai logbook dan timeline sebelumnya |
| Konversi | Minggu proyek 1 = minggu akademik 6 |

Timeline lama hanya memuat 10 minggu karena memakai minggu proyek 1–10. Itu
setara dengan minggu akademik 6–15. Minggu akademik 1–5 dan 16 tidak masuk
timeline lama.

## 2. Status per 14 Desember 2026

| Area | Kondisi |
|---|---|
| Fondasi aplikasi | Selesai |
| Autentikasi | Login Google, sesi, logout, hapus akun |
| Penyimpanan | SQLite per akun, lemari, outfit, riwayat, preferensi |
| Model 1 | Model 8 kelas TFLite berjalan di aplikasi |
| Warna | CIELAB LCh, 16 keluarga warna, mapping ke 14 warna tabel ML |
| Model 3 | Aturan harmoni dan lookup `ml_pair_score`; MLP belum di runtime |
| Integrasi | TFLite, kamera, crop, rekomendasi, dan fallback berjalan |
| QA | `flutter analyze` bersih; 215 test lulus; manual test belum lengkap |
| Dokumentasi | Logbook, laporan, bukti, dan rekap tersedia |

## 3. Jadwal 16 minggu

| Minggu akademik | Tanggal | Minggu proyek | Fokus | Commit dev | Status |
|---:|---|---:|---|---:|---|
| 1 | 24–30 Agustus 2026 | - | Belum ada commit proyek | 0 | Tidak ada pekerjaan |
| 2 | 31 Agustus–6 September 2026 | - | Belum ada commit proyek | 0 | Tidak ada pekerjaan |
| 3 | 7–13 September 2026 | - | Belum ada commit proyek | 0 | Tidak ada pekerjaan |
| 4 | 14–20 September 2026 | - | Commit pertama, kamera, router, Riverpod | 2 | Selesai |
| 5 | 21–27 September 2026 | - | Fondasi aplikasi, task breakdown, README branch | 3 | Selesai |
| 6 | 28 September–4 Oktober 2026 | 1 | Tidak ada commit baru; fondasi sudah dikerjakan minggu 4–5 | 0 | Selesai |
| 7 | 5–11 Oktober 2026 | 2 | Harmoni warna dan pengujian awal | 11 | Selesai |
| 8 | 12–18 Oktober 2026 | 3 | Pipeline Model 1, kualitas UI, lisensi dataset | 13 | Selesai |
| 9 | 19–25 Oktober 2026 | 4 | Laporan Milestone 1 | 0 | Laporan selesai |
| 10 | 26 Oktober–1 November 2026 | 5 | Dataset, latihan model, autentikasi | 31 | Selesai |
| 11 | 2–8 November 2026 | 6 | Integrasi SQLite, TFLite, fitur | 27 | Selesai sebagian |
| 12 | 9–15 November 2026 | 7 | Penutupan PR, galeri, crop, outfit | 46 | Selesai sebagian |
| 13 | 16–22 November 2026 | 8 | QA, fitur, publikasi status | 22 | Selesai sebagian |
| 14 | 23–29 November 2026 | 9 | QA lanjutan dan persiapan laporan | 31 | Selesai sebagian |
| 15 | 30 November–6 Desember 2026 | 10 | Freeze, build, demo | 6 | Tidak sesuai target |
| 16 | 7–13 Desember 2026 | 11 | Perbaikan akhir, PR #73–#88, merge ke main | 41 | Selesai |
| 17 | 14 Desember 2026 | - | Dokumen dan merge #89–#91 setelah jadwal 16 minggu | 6 | Di luar jadwal |

Catatan:

- Minggu 16 adalah minggu terakhir yang masuk jadwal akademik.
- Commit 14 Desember berada di minggu 17 dan hanya berisi dokumen/merge akhir.
- Jumlah commit diambil dari `origin/dev` per tanggal author.

## 4. Milestone

| Milestone | Tanggal | Kondisi |
|---|---|---|
| CP-1 Proposal | 2 Oktober 2026 | Selesai |
| CP-2 Milestone 1 | 24 Oktober 2026 | Selesai laporan; ML menyusul |
| CP-3 Milestone 2 | 27 November 2026 | Integrasi dan QA masih berjalan |
| CP-4 Final | 4 Desember 2026 | Pekerjaan berlanjut sampai 13 Desember |

## 5. Perubahan besar dataset

| Tahap | Dataset/kelas | Hasil |
|---|---|---|
| Awal | 3 dataset, 9 kelas | 33.667 gambar; test 5.051; akurasi 94,34 persen |
| Percobaan | 10 kelas dengan `other` | PR #32 closed; TFLite hanya benar 3/270 |
| Arahan dosen | Satu dataset untuk jenis, warna dipisah | Dataset dan kelas harus diputuskan ulang |
| Akhir | Fashion Product Images, 8 kelas | 44.419 valid; 41.488 mapped; 18.081 balanced; test 2.713; akurasi 87,43 persen |
| Warna | 16 keluarga internal ke 14 warna tabel ML | PR #75, #76, #87, #89 |

Dampak:

- Angka 94,34 persen tidak berlaku untuk model 8 kelas.
- Angka yang berlaku adalah 87,43 persen pada test katalog.
- Field test 8 kelas belum ada.

## 6. Perubahan sistem kerja

Ada tiga model pembagian yang pernah dipakai:

1. **Jobdesk per anggota** dengan estimasi jam.
2. **Kolam tugas terbuka** tanpa pemilik tetap.
3. **PIC mingguan** dengan target dan beban per minggu.

Konsekuensinya:

- kepemilikan tugas tidak konsisten;
- beberapa tugas tidak punya PIC;
- ada tugas yang ditutup tanpa pengganti;
- dokumen dan PR tidak selalu sinkron.

## 7. Jadwal per epic

| Epic | Status per 14 Desember |
|---|---|
| E1 Fondasi | Selesai |
| E2 Penyimpanan | Selesai untuk lemari, outfit, riwayat, preferensi |
| E3 Autentikasi | Selesai |
| E4 Model 1 | Model 8 kelas selesai dan terpasang |
| E5 Warna | LCh jalan; K-Means Dart belum |
| E6 Model 3 | Aturan dan lookup jalan; MLP belum runtime |
| E7 Integrasi | Selesai; latensi formal belum diukur |
| E8 Fitur | Sebagian; Admin Panel dihapus |
| E9 QA | Otomatis lulus; manual dan field test belum lengkap |
| E10 Dokumentasi | Berjalan; beberapa dokumen masih perlu diselaraskan |

## 8. Risiko yang masih terbuka

| Risiko | Mitigasi |
|---|---|
| Field test belum ada | Kumpulkan foto lapangan per kelas |
| Model 8 kelas masih katalog | Jangan klaim akurasi lapangan |
| Firebase belum teruji penuh | Uji Console, rules, offline |
| K-Means Dart belum | Implementasikan atau nyatakan ditunda |
| Segmenter belum | Jangan klaim integrasi |
| MLP belum mobile | Pertahankan lookup tabel |
| Dokumen minggu lama | Gunakan dokumen ini sebagai acuan penomoran |

## 9. Aturan penomoran

1. Semua jadwal baru memakai **minggu akademik 1–16**.
2. Jika perlu menyebut dokumen lama, tulis dua-duanya:
   `Minggu 6 akademik (minggu 1 proyek)`.
3. Jangan menulis “minggu 1” tanpa keterangan akademik/proyek.
4. File baru tidak boleh memakai nama `minggu-5` untuk periode 27 Oktober–1 November.
   Periode itu adalah minggu akademik 10.

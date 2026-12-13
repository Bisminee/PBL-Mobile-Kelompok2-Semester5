# Bahan Belajar Presentasi Sera-Z

Dokumen ini untuk semua anggota tim. Tujuannya supaya siapa pun bisa
menjelaskan produk, demo, arsitektur mobile, ML, QA, dan keterbatasan tanpa
menghafal slide.

Bahan ini disusun dari bukti di:

```text
Pembagian Tugas/bukti-presentasi-2026-12-13/
```

## 1. Fakta singkat

| Hal | Nilai |
|---|---|
| Produk | Aplikasi Flutter Sera-Z |
| Fungsi | Deteksi jenis pakaian, warna, skor outfit, rekomendasi |
| ML | TFLite on-device |
| Model aplikasi | YOLO11n-cls, 8 kelas |
| APK bukti | Build 2019 |
| Perangkat bukti | SM-A325F, Android 13 |
| Source acuan | `dev` commit `51cc7bc` |
| Analyze | Bersih |
| Test | 213 test lulus |
| Database APK | SQLite v7 |
| Akurasi model 8 kelas | 87,43 persen pada 2.713 foto katalog |
| Macro F1 | 79,65 persen |
| Top-3 | 98,12 persen |
| Warna LCh | 71,1 persen pada 45 foto |
| MLP | AUC 0,5701, hit@3 38,24 persen |
| Segmenter | Belum ada model dan integrasi |
| Admin Panel | Sudah dihapus |
| “Cara membaca” | Sudah dihapus |

## 2. Kalimat 30 detik

```text
Sera-Z adalah aplikasi Flutter yang membantu pengguna menilai pakaian.
Pengguna memotret pakaian, aplikasi mengenali jenis dan warna secara on-device
memakai TFLite, lalu memberi skor kecocokan atasan-bawahan dan rekomendasi
outfit. Semua foto dan lemari disimpan lokal; Firebase hanya dipakai untuk
login dan metadata preferensi.
```

## 3. Cara memakai bahan ini

Urutan belajar yang disarankan:

1. Baca `01-produk-dan-istilah.md` untuk memahami produk dan istilah.
2. Baca `02-alur-demo-dan-presentasi.md`, lalu coba demo sekali.
3. Baca `03-mobile-data-dan-firebase.md` untuk arsitektur aplikasi.
4. Baca `04-ml-dataset-dan-eksperimen.md` untuk semua angka ML.
5. Baca `05-qa-bukti-dan-klaim.md` untuk status pengujian.
6. Baca `06-tanya-jawab-dosen.md`, lalu latihan tanya jawab.
7. Pakai `lampiran-a-bukti-dan-cara-cek.md` saat ada pertanyaan bukti.
8. Pakai `lampiran-b-dataset-dan-referensi.md` saat ditanya sumber.

Latihan minimal:

- 1 kali menjelaskan produk dalam 30 detik;
- 1 kali demo 5 menit;
- 1 kali menjelaskan akurasi 87,43 persen dan batasnya;
- 1 kali menjelaskan kenapa 94,34 persen bukan angka model sekarang;
- 5 pertanyaan acak dari `06-tanya-jawab-dosen.md`.

## 4. Dokumen

| Dokumen | Isi |
|---|---|
| `01-produk-dan-istilah.md` | Produk, alur layar, istilah, fitur |
| `02-alur-demo-dan-presentasi.md` | Susunan presentasi, demo, fallback |
| `03-mobile-data-dan-firebase.md` | Flutter, TFLite, SQLite, Firebase |
| `04-ml-dataset-dan-eksperimen.md` | Dataset, model, angka, penyebab |
| `05-qa-bukti-dan-klaim.md` | Test, bug, status klaim |
| `06-tanya-jawab-dosen.md` | Pertanyaan dosen dan jawaban |
| `lampiran-a-bukti-dan-cara-cek.md` | Bukti mentah dan cara verifikasi |
| `lampiran-b-dataset-dan-referensi.md` | Dataset, lisensi, sumber |

## 5. Batas klaim

Boleh:

```text
Model 8 kelas mencapai 87,43 persen pada test set katalog 2.713 foto.
```

Tidak boleh:

```text
Model sudah 94,34 persen di aplikasi.
Model sudah terbukti akurat pada semua foto pengguna.
Firebase sudah terbukti menyimpan preferensi.
Segmenter sudah terintegrasi.
```

Angka 94,34 persen milik model 9 kelas lama. Model yang sekarang 8 kelas.

## 6. Aturan presentasi

- Jangan membaca slide.
- Setiap angka harus disertai konteks: data apa, berapa sampel, model apa.
- Jika tidak tahu, katakan belum diuji. Jangan mengarang.
- Jangan mencampur APK 2019 dengan branch lokal v9.
- Jangan mencampur akurasi katalog dengan akurasi foto lapangan.
- Semua anggota boleh menjawab bagian mana pun. Pembagian pembicara hanya
  untuk alur, bukan pembagian pemahaman.

## 7. Bukti utama

```text
Pembagian Tugas/bukti-presentasi-2026-12-13/README.md
Pembagian Tugas/bukti-presentasi-2026-12-13/01-build-test-dan-perangkat.md
Pembagian Tugas/bukti-presentasi-2026-12-13/02-ml-angka-dan-alasan.md
Pembagian Tugas/bukti-presentasi-2026-12-13/03-klaim-qa-dan-celah-bukti.md
Pembagian Tugas/bukti-presentasi-2026-12-13/04-akurasi-katalog-8-kelas.md
```

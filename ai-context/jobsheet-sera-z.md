# Konteks Jobsheet Sera-Z

Berkas ini merangkum lima jobsheet Sera-Z untuk dipakai agen AI dan anggota tim.
Sumber asli berada di `D:\Kuliah\Semester5\Jobsheet Sera-Z` dan tidak diubah.
Jobsheet adalah panduan eksperimen; kode dan data aktual tetap menjadi sumber
kebenaran.

## 1. Peta jobsheet

| Jobsheet | Fase | Notebook | Artefak utama | Estimasi |
|---|---|---|---|---|
| 01 | Segmenter pakaian | `ml/notebooks/01_segmenter_pakaian.ipynb` | `masks/`, `segmenter/`, `keypoints/` | 60-120 menit |
| 02 | Classifier pakaian | `ml/notebooks/02_classifier_pakaian.ipynb` | `classifier/` | 60-180 menit |
| 03 | Ekstraksi warna KMeans | `ml/notebooks/03_warna_kmeans.ipynb` | `colors/` | 30-90 menit |
| 04 | Audit kualitas | `ml/notebooks/04_audit_kualitas.ipynb` | `reviews/` | 30-90 menit per putaran |
| 05 | Kalibrasi dan latih ulang | notebook 01-04 | model atau mapping versi baru | 1-3 hari per putaran |

## 2. Jobsheet 01 - Segmenter Pakaian

### Tujuan

Membuat mask pakaian yang layak, menyiapkan dataset segmentasi, dan melatih
segmenter ringan. Pekerjaan ini harus selesai sebelum classifier dan warna.

### Prasyarat

- Akun Google untuk membuka Colab.
- Google Drive dengan folder `MyDrive/Sera-Z`.
- Dataset Kaggle `paramaggarwal/fashion-product-images-dataset`.
- Runtime Colab GPU disarankan.
- Notebook dibuka dari `ml/notebooks/01_segmenter_pakaian.ipynb`.

### Struktur artefak

```text
MyDrive/Sera-Z/artifacts/
  manifest/
  masks/
  segmenter/
  keypoints/
```

### Alur kerja

1. Mount Drive dan jalankan konfigurasi.
   - Project: `/content/drive/MyDrive/Sera-Z`
   - Artefak: `/content/drive/MyDrive/Sera-Z/artifacts`
   - Dataset: `/content/drive/MyDrive/Sera-Z/datasets/fashion-product-images`
   - Audit: folder artefak terbentuk dan tidak ada error izin Drive.
2. Buat manifest.
   - Output: `dataset_manifest.csv`, `train.csv`, `val.csv`, `test.csv`.
   - Kolom: `id`, `image_path`, `masterCategory`, `articleType`, `subCategory`,
     `baseColour`.
   - `articleType` harus tetap ada; `masterCategory` diisi hasil relabel.
   - Audit: jumlah manifest masuk akal, 8 kelas muncul, dan tidak ada path gambar
     kosong.
3. Buat pseudo-mask dengan SegFormer B2 Clothes.
   - Output: `masks/<id>.png`, `mask_stats.csv`, `audit_preview.png`.
   - Status mask: `ok`, `too_small`, `too_large`.
   - Target: minimal 70 persen `ok`.
   - Jika `too_small` lebih dari 30 persen, hentikan dan periksa domain gambar.
   - `audit_preview.png` adalah gambar asli dengan overlay mask merah.
4. Audit visual minimal 30 mask acak.
   - Pakaian masuk mask.
   - Latar tidak masuk mask.
   - Bagian tubuh tidak dianggap pakaian.
   - Mask tidak kosong.
   - Jika kualitas buruk, periksa gambar dan label; jangan langsung melatih
     student.
5. Latih segmenter ringan.
   - Set `RUN_TRAIN = True`.
   - Output: `segmenter/unet.keras` dan `segmenter/segmenter.tflite`.
   - Target: IoU validasi minimal 0,70; ukuran TFLite di bawah 20 MB; bagian
     utama pakaian tidak hilang.
6. Keypoint opsional.
   - Set `RUN_KEYPOINTS = True`.
   - Output: `keypoints/keypoints.json`.
   - Keypoint hanya titik geometris, bukan keypoint semantik. Jangan memakainya
     sebagai penentu utama jenis pakaian.

### Checklist audit

- [ ] Manifest 8 kelas terbentuk.
- [ ] `articleType` tidak hilang.
- [ ] Mask `ok` minimal 70 persen.
- [ ] Minimal 30 mask diperiksa visual.
- [ ] Segmenter TFLite terbentuk jika training dijalankan.
- [ ] Ukuran model di bawah 20 MB.
- [ ] Keypoint hanya dijalankan jika diperlukan.

### Troubleshooting

| Masalah | Tindakan |
|---|---|
| Dataset tidak ditemukan | Jalankan `kagglehub.dataset_download` atau perbaiki path |
| SegFormer gagal dimuat | Periksa koneksi dan instalasi `transformers` |
| Mask kosong | Periksa domain foto, model guru, dan fallback |
| Training kehabisan RAM | Kurangi `MAX_PER_CLASS` dan `BATCH_SIZE` |
| TFLite gagal | Periksa operasi model dan gunakan float16 |

## 3. Jobsheet 02 - Classifier Pakaian

### Tujuan

Membandingkan classifier pada gambar asli dan crop mask, lalu memilih model
yang layak untuk aplikasi.

### Prasyarat

- Jobsheet 01 selesai.
- `artifacts/manifest/` dan `artifacts/masks/` tersedia.
- Runtime Colab GPU disarankan.

### Dua mode

| Mode | Input | Tujuan |
|---|---|---|
| `raw` | Gambar asli | Baseline |
| `mask` | Crop pakaian dengan latar putih | Menguji manfaat segmentasi |

### Alur kerja

1. Konfigurasi notebook.
   - `CROP_MODE = "mask"`
   - `MAX_PER_CLASS = 300`
   - `RUN_TRAIN = True`
   - `RUN_EXPORT = True`
   - `MAX_PER_CLASS = 0` hanya jika data dan waktu cukup.
2. Buat dataset crop.
   - Output: `classifier/dataset_mask/train/<kelas>/`,
     `val/<kelas>/`, `test/<kelas>/`.
   - Audit: jumlah per split benar, folder berisi 8 kelas, crop tidak kosong,
     dan latar putih tidak menutupi pakaian.
3. Training.
   - Output: `classifier/runs/classifier_mask/weights/best.pt`.
   - Audit: tidak OOM, kurva validasi tidak terus turun, dan tidak ada kelas
     yang hilang.
4. Evaluasi.
   - Output: `classifier/metrics_mask.json`.
   - Target: top-1 minimal 80 persen, macro F1 minimal 75 persen, dan recall
     kelas minoritas masuk akal.
5. Ekspor TFLite.
   - Output: `classifier/classifier_mask.tflite` dan `labels.json`.
   - Audit: output 8 kelas, shape input dicatat, ukuran di bawah 20 MB, dan
     TFLite diuji dengan preprocessing aplikasi, bukan hanya Python.
6. Ulangi mode `raw`.
   - Bandingkan `metrics_raw.json` dan `metrics_mask.json`.
   - Pilih mode yang lebih baik, bukan yang terlihat lebih mahal.

### Checklist audit

- [ ] Dataset mask dan raw terbentuk.
- [ ] Training selesai.
- [ ] Metrik test tercatat.
- [ ] TFLite terbentuk.
- [ ] Shape input sesuai aplikasi.
- [ ] Perbandingan raw vs mask ditulis.

### Troubleshooting

| Masalah | Tindakan |
|---|---|
| Mask tidak ditemukan | Jalankan Jobsheet 01 |
| Crop kosong | Periksa bounding box dan coverage mask |
| GPU OOM | Turunkan batch atau `MAX_PER_CLASS` |
| Akurasi rendah | Periksa label, imbalance, dan crop |
| TFLite berbeda dari Python | Periksa preprocessing dan layout input |

## 4. Jobsheet 03 - Ekstraksi Warna KMeans

### Tujuan

Mengekstrak warna dominan dengan KMeans di ruang Lab, memakai mask pakaian,
lalu memetakan hasil ke 16 keluarga warna.

### Prinsip warna

- 16 warna adalah acuan utama.
- `multicolor` adalah kategori khusus.
- `other` tidak dipakai sebagai warna. Jika muncul, petakan ke warna terdekat.
- Notebook ini tidak membuat skor pasangan warna.
- Skor pasangan 16 warna menunggu penilaian pengguna.

### Alur kerja

1. Konfigurasi.
   - `MAX_IMAGES = 300`
   - `K = 4`
   - `MAX_IMAGES = 0` untuk seluruh data test.
2. Ekstraksi.
   - Output: `colors/color_results.csv`, `colors/palette_16.json`.
   - Kolom: `id`, `family`, `hex`, `share_top1`, `share_top2`, `status`,
     `source`, `second_family`.
   - `source` dapat berupa `mask` atau `center_crop`.
3. Audit hasil.
   - `source=mask` lebih banyak daripada `center_crop`.
   - `status=ok` minimal 90 persen.
   - `multicolor` hanya muncul saat dua cluster kuat dan berjauhan.
   - Tidak ada `other` sebagai warna.
4. Ringkasan.
   - Jumlah warna per keluarga.
   - Jumlah mask vs center crop.
   - Rata-rata `share_top1`.
   - Jumlah kegagalan.
5. Rencana database 16 warna.
   - Notebook tidak mengubah database.
   - Rencana lama: naikkan versi ke 6, isi 16 warna di `ref_color`, normalisasi
     `wardrobe_item.color_family`, regenerasi tabel ML, dan simpan
     `legacy_family`.
   - Regenerasi `ml_pair_score` adalah task terpisah dan menunggu penilaian
     pengguna.

### Checklist audit

- [ ] `color_results.csv` ada.
- [ ] `palette_16.json` berisi 16 warna.
- [ ] `multicolor` terpisah.
- [ ] `other` tidak muncul sebagai warna.
- [ ] Mask dipakai pada mayoritas sampel.
- [ ] Rencana migrasi database dicatat.

### Troubleshooting

| Masalah | Tindakan |
|---|---|
| Mask tidak ada | Jalankan Jobsheet 01 |
| Warna selalu abu-abu | Periksa decode gambar dan mask |
| Terlalu banyak `multicolor` | Naikkan ambang share atau periksa segmenter |
| Warna gelap salah | Periksa ruang Lab dan titik acuan |
| Data test habis | Ubah `MAX_IMAGES` atau jalankan ulang split |

## 5. Jobsheet 04 - Audit Kualitas

### Tujuan

Menyediakan UI review di notebook untuk menerima, merevisi, atau menolak hasil
warna dan segmenter.

### Prasyarat

- Jobsheet 01-03 selesai.
- Google Drive aktif.
- `ipywidgets` tersedia di Colab.

### UI review

Setiap sampel menampilkan gambar asli, overlay mask, warna hasil, dan keypoint
jika tersedia. Tombol:

| Tombol | Arti |
|---|---|
| Terima | Hasil sudah sesuai |
| Revisi | Hampir benar, perlu perbaikan |
| Tolak | Hasil salah |

### Alur kerja

1. Konfigurasi.
   - `REVIEW_TARGET = "color"`
   - `REVIEWER = "Bisma"`
   - `REVIEW_ROUND = 1`
   - `MAX_ITEMS = 100`
2. Review warna.
   - Lihat warna asli dan family hasil.
   - Pilih Terima, Revisi, atau Tolak.
   - Jika Revisi, pilih warna yang benar dan tambahkan catatan.
   - Output: `reviews/color_reviews.csv`.
3. Review segmenter.
   - Set `REVIEW_TARGET = "segmenter"`.
   - Periksa mask menutup pakaian, tidak mengambil latar, dan keypoint stabil.
   - Output: `reviews/segmenter_reviews.csv`.
4. Ringkasan.
   - Output: `reviews/decision_summary.json`.
   - `LULUS` jika pass rate minimal 80 persen; `REVISI` jika di bawah 80 persen.

### Checklist audit

- [ ] Minimal 100 sampel warna direview.
- [ ] Minimal 100 sampel mask direview.
- [ ] Setiap revisi memiliki catatan.
- [ ] CSV tersimpan di Drive.
- [ ] Status warna dan segmenter dicatat.
- [ ] Review tidak mengubah model.

### Troubleshooting

| Masalah | Tindakan |
|---|---|
| Widget tidak muncul | Install `ipywidgets`, jalankan ulang sel |
| Gambar tidak ditemukan | Periksa path manifest |
| Review dobel | Notebook melewati ID yang sudah ada |
| Tombol tidak merespons | Jalankan ulang sel UI; jangan tutup output |
| CSV tidak tersimpan | Periksa izin Drive |

## 6. Jobsheet 05 - Kalibrasi Ulang dan Latih Ulang

### Tujuan

Menentukan apakah hasil review cukup diperbaiki dengan kalibrasi, atau perlu
melatih ulang segmenter/classifier.

### Prinsip tindakan

| Komponen | Tindakan |
|---|---|
| Warna | Kalibrasi mapping dan threshold |
| Segmenter | Kalibrasi mask threshold; retrain jika salah sistematis |
| Classifier | Kalibrasi confidence; retrain jika performa rendah |

Warna tidak dilatih ulang dengan KMeans. Latih ulang warna hanya jika nanti
diganti classifier warna terlatih.

### Data yang dibaca

```text
artifacts/reviews/color_reviews.csv
artifacts/reviews/segmenter_reviews.csv
artifacts/reviews/decision_summary.json
```

### Langkah 1 - Rekap hasil review

Hitung jumlah Terima, Revisi, Tolak; pass rate; confusion warna; coverage mask;
stabilitas keypoint; dan kelas yang paling sering salah.

| Kondisi | Tindakan |
|---|---|
| Pass rate minimal 80 persen | Lanjut ke evaluasi akhir |
| 70-79 persen | Kalibrasi threshold lalu review ulang |
| Di bawah 70 persen | Perbaiki data, mask, atau model |
| Satu kelas selalu salah | Periksa label dan data kelas itu |
| Mask sering gagal | Perbaiki segmenter |

### Langkah 2 - Klasifikasi kesalahan

| Gejala | Penyebab | Tindakan |
|---|---|---|
| Navy menjadi biru | Batas warna | Kalibrasi warna |
| Maroon menjadi merah | Titik acuan | Kalibrasi warna |
| Mask mengambil latar | Segmenter | Kalibrasi coverage/morphology |
| Mask kosong | Domain gambar | Perbaiki data/fallback |
| Warna benar, pengguna tidak suka | Skor pasangan | Perbaiki harmoni/skor, bukan warna |
| Classifier salah | Data/model | Retrain classifier |
| Keypoint tidak stabil | Skeleton/mask | Perbaiki mask atau keypoint |
| Semua warna gelap | Preprocessing | Periksa decode dan Lab |

### Langkah 3 - Kalibrasi warna

Yang boleh diubah: jarak warna, titik acuan 16 warna, ambang gelap/terang,
aturan `multicolor`, dan pemetaan `other` ke warna terdekat. Jangan mengubah
data test. Gunakan data review putaran sebelumnya.

### Langkah 4 - Kalibrasi segmenter

Yang boleh diubah: ambang confidence, minimum/maksimum coverage, morphology,
minimum area, dan fallback crop. Retrain jika mask masih salah sistematis.

### Langkah 5 - Latih ulang classifier

Latih ulang jika macro F1 rendah, satu kelas banyak salah, crop mask sudah benar
tetapi classifier tetap salah, atau data baru sudah cukup.

Langkah: perbaiki manifest dan label, tambah data kelas lemah, bagi ulang
train/validation/test, jalankan Jobsheet 02 dengan mode yang dipilih, bandingkan
metrik lama dan baru, lalu ekspor TFLite baru.

### Langkah 6 - Latih ulang segmenter

Latih ulang jika mask salah sistematis, IoU rendah, atau coverage tidak stabil.
Perbaiki pseudo-mask dan audit manual, tambah contoh gagal, jalankan Jobsheet 01
dengan `RUN_TRAIN=True`, evaluasi IoU, lalu ekspor TFLite baru.

### Jumlah putaran

| Komponen | Sampel per putaran | Total |
|---|---:|---:|
| Warna | 100 | 300-500 |
| Mask | 100 | 200-300 |
| Keypoint | 50 | 100-200 |

Lakukan 2-3 putaran. Hentikan jika pass rate minimal 80 persen, dua putaran
terakhir tidak membaik, atau data baru sudah stabil.

### Versi

Gunakan nama `segmenter_v1`, `classifier_mask_v1`, `classifier_raw_v1`, dan
`color_mapping_v1`. Jangan menimpa model lama tanpa menyimpan versi.

### Checklist akhir

- [ ] Rekap review dibuat.
- [ ] Penyebab kesalahan diklasifikasikan.
- [ ] Kalibrasi atau retraining dipilih dengan alasan.
- [ ] Data test tidak dipakai untuk kalibrasi.
- [ ] Model baru dievaluasi pada data holdout.
- [ ] Hasil baru dibandingkan dengan versi lama.
- [ ] Status akhir LULUS/REVISI/TOLAK dicatat.

### Troubleshooting

| Masalah | Tindakan |
|---|---|
| Pass rate tidak naik | Ganti pendekatan, jangan menambah putaran tanpa perubahan |
| Model baru lebih buruk | Kembali ke versi lama dan periksa data |
| Review tidak konsisten | Perjelas kriteria dan kalibrasi antar-reviewer |
| Data test bocor | Pisahkan ulang berdasarkan `product_id` |
| Warna tetap salah | Periksa mask, pencahayaan, dan titik acuan |

## 7. Catatan Implementasi Repo

Bagian ini bukan isi jobsheet, tetapi diperlukan agar konteks tidak salah dibaca.

- Database aplikasi saat ini versi 8, bukan versi 6 seperti rencana lama di
  Jobsheet 03. Migrasi 16 warna, `ml_family`, 8 kelas model, dan audit
  `wardrobe_item` sudah ada.
- Tabel `ml_pair_score`, `ml_style`, dan `ml_formality` masih memakai 14 warna.
  Jangan mengklaim skor pasangan 16 warna sebelum tabel dan data penilaiannya
  dibuat.
- `ref_color.ml_family` menjadi jembatan dari 16 warna aplikasi ke tabel ML 14
  warna.
- Ekstraksi warna aplikasi masih memakai HSV, bukan KMeans Dart. Aturan
  `multicolor` dan pemetaan 16 warna sudah ditambahkan di
  `lib/services/color_extractor.dart`.
- Notebook Jobsheet 03 tetap menjadi acuan eksperimen KMeans; jangan mengubah
  jobsheet saat memperbaiki notebook.
- Review warna dan segmenter dengan satu penilai hanya pilot atau validasi
  kualitatif. Compatibility dan klaim model tervalidasi penuh membutuhkan
  penilai dan data yang lebih banyak.
- `outfit_item` sudah many-to-many, tetapi model `Outfit`, UI, dan riwayat masih
  membatasi dua item. Perluasan ke multi-item adalah fase database v9.
- Admin tidak berada di aplikasi mobile. Admin akan menjadi website terpisah
  yang read-only.

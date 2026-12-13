# Lampiran B - Dataset dan Referensi

## 1. Dataset klasifikasi

### Clothing Dataset Full

- Sumber: Kaggle `agrigorev/clothing-dataset-full`
- Lisensi: CC0 1.0
- Peran: foto pakaian umum
- Jumlah mentah: 11.524
- Setelah filter 9 kelas: 3.730

### Fashion Product Images

- Sumber: Kaggle `paramaggarwal/fashion-product-images-dataset`
- Lisensi: MIT
- Peran: katalog produk, data utama model 8 kelas
- Jumlah gambar valid pada snapshot: 44.419
- Dipakai untuk:
  - 9 kelas lama;
  - 8 kelas sekarang;
  - test katalog 2.713 foto.

### Clothes Dataset Carousell

- Sumber: Kaggle `ryanbadai/clothes-dataset`
- Lisensi: MIT
- Peran: foto marketplace untuk robustness
- Jumlah: 7.500

### Polyvore

- Sumber: `Marqo/polyvore`
- Lisensi: Apache-2.0
- Peran: eksperimen MLP skor outfit
- Revisi: `8c782ee447faf2d2a0402ac883cf07d3b3f43e1c`

## 2. Dataset yang tidak dipakai

Dataset dengan lisensi non-komersial atau tidak jelas tidak dipakai, misalnya
DeepFashion dan variannya. Alasan: risiko legal dan etika.

## 3. Pembagian data

### 9 kelas lama

```text
sebelum dedup : 34.077
setelah dedup : 33.667
train         : 23.566
val           : 5.050
test          : 5.051
```

### 8 kelas sekarang

```text
valid images : 44.419
mapped       : 41.488
balanced     : 18.081
train        : 12.656
val          : 2.712
test         : 2.713
seed         : 42
```

## 4. Referensi model dan framework

| Teknologi | Sumber |
|---|---|
| YOLO11n-cls | Ultralytics |
| TensorFlow Lite | TensorFlow |
| Flutter | flutter.dev |
| Riverpod | riverpod.dev |
| go_router | pub.dev |
| Firebase Auth | Firebase |
| Cloud Firestore | Firebase |
| SQLite | sqlite.org |
| MobileNetV2 | PyTorch/TorchVision |

## 5. Dokumen laporan

```text
ml/reports/dataset_summary.md
ml/reports/model1_test_summary.json
ml/reports/model1_test_report.txt
ml/reports/baseline_mobilenetv2_report.txt
ml/reports/validasi-warna-m62.md
ml/reports/model3_mlp_notebook_metrics.json
```

## 6. PR dan perubahan penting

| PR | Isi |
|---|---|
| #75 | Warna LCh dan validasi |
| #77 | MLP skor outfit |
| #79 | Uji fungsional black-box lama |
| #80 | Perbaikan onboarding berulang |
| #81 | Perbaikan layar merah dialog |
| #82 | Perbaikan login tanpa internet |
| #83 | Perbaikan hapus akun |
| #84 | Evaluasi pencocokan jenis |
| #85 | Sinkronisasi preferensi startup |
| #86 | Hapus Admin Panel |
| #88 | Hapus panduan “Cara membaca” |

PR #87 masih terbuka. Jangan menggabungkan sebelum ada pengujian.

## 7. File kode penting

```text
lib/main.dart
lib/config/app_router.dart
lib/config/app_routes.dart
lib/services/camera_service.dart
lib/services/garment_classifier.dart
lib/services/color_extractor.dart
lib/services/outfit_engine.dart
lib/services/local_db.dart
lib/services/recommender.dart
lib/services/user_preferences.dart
lib/services/saved_outfit_actions.dart
lib/screens/home/home_screen.dart
```

## 8. File evaluasi

```text
ml/scripts/15_eval_pencocokan_jenis.py
Pembagian Tugas/bukti-presentasi-2026-12-13/tools/build_katalog_8kelas.py
```

## 9. Istilah lisensi

- CC0: domain publik, bebas dipakai.
- MIT: bebas dipakai dengan mencantumkan lisensi.
- Apache-2.0: bebas dipakai dengan mencantumkan lisensi dan perubahan.

## 10. Catatan sumber

- Angka 94,34 persen: model 9 kelas lama.
- Angka 87,43 persen: model 8 kelas pada test katalog 2.713 foto.
- Angka 71,1 persen: warna LCh pada 45 foto.
- Angka AUC 0,5701: MLP notebook, bukan aplikasi.
- Segmenter: belum ada model dan integrasi.

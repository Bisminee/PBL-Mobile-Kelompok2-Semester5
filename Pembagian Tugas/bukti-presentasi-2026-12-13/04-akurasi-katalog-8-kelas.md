# 04 - Akurasi Katalog Model 8 Kelas

Dokumen ini menjawab satu pertanyaan: berapa akurasi model 8 kelas yang
benar-benar dipasang di aplikasi, diukur pada test set katalog.

Hasil: **akurasi 87,43 persen** pada 2.713 foto, macro F1 79,65 persen, top-3
98,12 persen.

Ini bukan akurasi foto lapangan.

## 1. Model yang diuji

| Item | Nilai |
|---|---|
| Berkas | `assets/models/yolo11n_cls.tflite` |
| Ukuran | 6.184.812 byte |
| SHA-256 | `f87ee277f7bb4aa403a3f9ca5c2c3a16d79e887d2e0ab1b50cbe894a9ee9def7` |
| Label | 8 kelas |
| Input | `[1, 3, 224, 224]` float32 NCHW |
| Preprocessing | EXIF, resize sisi pendek 224 nearest, center crop, 0..1, NCHW |

Bukti: `raw/model-info.txt`, `raw/model-8-kelas-metadata.json`.

## 2. Test set

Sumber: `PBL\ml\data\raw\fashion-products` (Fashion Product Images).

Pembuatan test set mengikuti notebook `test_dataset_Yolov11n.ipynb`:

| Tahap | Jumlah |
|---|---:|
| Gambar valid | 44.419 |
| Gambar terpetakan ke 8 kelas | 41.488 |
| Setelah balancing maksimal 3.000 per kelas | 18.081 |
| Train | 12.656 |
| Validation | 2.712 |
| Test | 2.713 |

Rincian test per kelas:

| Kelas | Jumlah |
|---|---:|
| accessories | 450 |
| bag | 450 |
| bottomwear | 412 |
| footwear | 450 |
| one piece | 74 |
| other | 380 |
| outerwear | 47 |
| topwear | 450 |

Seed: 42. Split: 70/15/15 stratified. Hanya folder test yang diekspor.

Bukti: `raw/katalog-8kelas-split-info.json`,
`raw/katalog-8kelas-manifest.csv`.

## 3. Hasil

| Metrik | Nilai |
|---|---:|
| Accuracy | 0,8743 atau 87,43 persen |
| Macro F1 | 0,7965 atau 79,65 persen |
| Top-3 accuracy | 0,9812 atau 98,12 persen |
| Jumlah foto | 2.713 |

### Per kelas

| Kelas | Precision | Recall | F1 | Support |
|---|---:|---:|---:|---:|
| accessories | 0,6804 | 0,9178 | 0,7815 | 450 |
| bag | 0,9767 | 0,8378 | 0,9019 | 450 |
| bottomwear | 0,9612 | 0,9612 | 0,9612 | 412 |
| footwear | 0,9977 | 0,9489 | 0,9727 | 450 |
| one piece | 0,7857 | 0,2973 | 0,4314 | 74 |
| other | 0,8875 | 0,9132 | 0,9001 | 380 |
| outerwear | 0,4667 | 0,7447 | 0,5738 | 47 |
| topwear | 0,9197 | 0,7889 | 0,8493 | 450 |

## 4. Arti hasil

Model lulus ambang internal script:

```text
Accuracy minimal : 0,80
Macro F1 minimal : 0,75
Status           : LULUS
```

Tetapi angka ini harus dibaca dengan batas berikut:

- foto berasal dari katalog yang sama dengan data latih;
- bukan foto kamera pengguna;
- kelas `outerwear` hanya 47 foto dan `one piece` 74 foto;
- tidak ada pengujian pada dua perangkat atau kondisi cahaya berbeda;
- split dibuat ulang dari kode notebook dan seed 42. Jika training 8 kelas
  memakai split lain, hasil ini adalah proksi, bukan test resmi training.

## 5. Kesalahan yang terlihat

Dari 2.713 foto, 341 salah prediksi.

Pola terbanyak:

| Kebenaran | Prediksi | Jumlah |
|---|---|---:|
| bag | accessories | 60 |
| topwear | accessories | 55 |
| topwear | outerwear | 35 |
| other | accessories | 28 |
| one piece | accessories | 24 |
| accessories | other | 22 |
| one piece | topwear | 19 |

Penyebab yang paling masuk akal:

- aksesori kecil sering tertukar dengan tas atau pakaian;
- `topwear` dan `outerwear` mirip saat jaket tipis atau kemeja luar;
- `one piece` jarang dan mudah tertukar dengan atasan;
- model lebih sering memprediksi `accessories` daripada kelas lain.

## 6. Ambang aplikasi 0,70

| Ukuran | Nilai |
|---|---:|
| Pakaian yang lolos ambang | 87,48 persen |
| Akurasi pakaian yang lolos | 92,36 persen |
| Pakaian salah tetapi yakin | 156 |
| Bukan pakaian yang ditolak | 93,42 persen |

Artinya ambang 0,70 membuang sebagian pakaian yang sebenarnya bisa dikenali,
tetapi pakaian yang lolos memiliki akurasi lebih tinggi. Trade-off ini harus
dijelaskan saat presentasi.

## 7. Kenapa bukan 94,34 persen

`94,34 persen` adalah hasil model 9 kelas lama pada 5.051 foto test dari tiga
dataset. Model aplikasi sekarang adalah 8 kelas dan diuji pada 2.713 foto
katalog.

Dua angka itu berbeda:

- jumlah kelas berbeda;
- data test berbeda;
- waktu training berbeda;
- model yang diuji berbeda.

Jadi `94,34` tidak boleh dipakai untuk model 8 kelas. `87,43` juga tidak boleh
dibandingkan langsung sebagai penurunan kualitas tanpa menjelaskan perbedaan
test set.

## 8. Reproduksi

Script pembuat test:

```text
Pembagian Tugas/bukti-presentasi-2026-12-13/tools/build_katalog_8kelas.py
```

Script evaluasi:

```text
ml/scripts/15_eval_pencocokan_jenis.py
```

Perintah:

```powershell
py -3.11 ... build_katalog_8kelas.py `
  --raw D:\Kuliah\Semester5\PBL\ml\data\raw\fashion-products `
  --out C:\...\sera_katalog_8kelas_test --force

D:\Kuliah\Semester5\PBL\ml\.venv\Scripts\python.exe `
  ml\scripts\15_eval_pencocokan_jenis.py `
  --field C:\...\sera_katalog_8kelas_test `
  --model assets\models\yolo11n_cls.tflite `
  --labels assets\models\labels.txt `
  --out "Pembagian Tugas\bukti-presentasi-2026-12-13\raw\eval-katalog-8kelas"
```

## 9. Bukti mentah

```text
raw/eval-katalog-8kelas/m6_4_pencocokan_jenis_summary.json
raw/eval-katalog-8kelas/m6_4_pencocokan_jenis_report.txt
raw/eval-katalog-8kelas/m6_4_pencocokan_jenis_confusion_matrix.png
raw/eval-katalog-8kelas/m6_4_pencocokan_jenis_threshold_sweep.csv
raw/katalog-8kelas-split-info.json
raw/katalog-8kelas-manifest.csv
```

## 10. Kalimat yang boleh dipakai

```text
Model 8 kelas yang terpasang di aplikasi mencapai akurasi 87,43 persen,
macro F1 79,65 persen, dan top-3 98,12 persen pada 2.713 foto test set
katalog Fashion Product Images. Ini bukan akurasi foto lapangan.
```

Jangan menulis:

```text
Model sudah terbukti akurat di semua kondisi pengguna.
```

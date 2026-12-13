# 04 - ML, Dataset, dan Eksperimen

## 1. Tiga komponen ML

| Komponen | Tugas | Status |
|---|---|---|
| Model 1 | Klasifikasi jenis pakaian | Jalan di aplikasi |
| Modul 2 | Warna dominan | Jalan di aplikasi, validasi terbatas |
| Model 3 | Skor kecocokan outfit | Eksperimen, belum di aplikasi |

## 2. Dataset

### Dataset 9 kelas lama

Tiga dataset:

| Dataset | Lisensi | Peran |
|---|---|---|
| Clothing Dataset Full | CC0 | Foto pakaian umum |
| Fashion Product Images | MIT | Katalog produk |
| Clothes Dataset Carousell | MIT | Foto marketplace |

Jumlah pada laporan lama:

```text
sebelum dedup : 34.077
setelah dedup : 33.667
train         : 23.566
validation    : 5.050
test          : 5.051
```

Sembilan kelas lama:

```text
dress, long_pants, long_sleeve, outerwear, shirt,
shoes, shorts, skirt, tshirt
```

### Dataset 8 kelas sekarang

Sumber test katalog: Fashion Product Images.

```text
gambar valid          : 44.419
terpetakan ke 8 kelas : 41.488
setelah balancing     : 18.081
train                 : 12.656
validation            : 2.712
test                  : 2.713
```

Delapan kelas sekarang:

```text
accessories, bag, bottomwear, footwear,
one piece, other, outerwear, topwear
```

Test per kelas:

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

## 3. Model klasifikasi

Model yang dipakai aplikasi:

```text
YOLO11n-cls
input  : 1 x 3 x 224 x 224 float32 NCHW
output : 1 x 8 softmax
ukuran : 6.184.812 byte
sha256 : f87ee277f7bb4aa403a3f9ca5c2c3a16d79e887d2e0ab1b50cbe894a9ee9def7
```

Alasan memilih YOLO11n-cls:

- model kecil, cocok untuk on-device;
- punya bobot pretrained ImageNet;
- bisa fine-tuning untuk klasifikasi;
- ekspor TFLite tersedia;
- latensi lebih ringan daripada model besar.

Pembanding:

| Model | Akurasi | Macro F1 | Catatan |
|---|---:|---:|---|
| MobileNetV2 baseline | 89,4 persen | 79,3 persen | 9 kelas, 5.050 test |
| YOLO11n-cls lama | 94,34 persen | 89,48 persen | 9 kelas, 5.051 test |
| YOLO11n-cls 8 kelas | 87,43 persen | 79,65 persen | 8 kelas, 2.713 test |

Angka pembanding tidak boleh dibandingkan langsung karena dataset, kelas, dan
test set berbeda.

## 4. Hasil model 8 kelas

| Metrik | Nilai |
|---|---:|
| Accuracy | 87,43 persen |
| Macro F1 | 79,65 persen |
| Top-3 accuracy | 98,12 persen |
| Test | 2.713 foto katalog |

Per kelas:

| Kelas | Precision | Recall | F1 |
|---|---:|---:|---:|
| accessories | 0,6804 | 0,9178 | 0,7815 |
| bag | 0,9767 | 0,8378 | 0,9019 |
| bottomwear | 0,9612 | 0,9612 | 0,9612 |
| footwear | 0,9977 | 0,9489 | 0,9727 |
| one piece | 0,7857 | 0,2973 | 0,4314 |
| other | 0,8875 | 0,9132 | 0,9001 |
| outerwear | 0,4667 | 0,7447 | 0,5738 |
| topwear | 0,9197 | 0,7889 | 0,8493 |

Interpretasi:

- `bottomwear` dan `footwear` kuat;
- `bag` presisi tinggi tetapi recall 83,78 persen;
- `accessories` recall tinggi tetapi precision rendah;
- `one piece` paling lemah, recall 29,73 persen;
- `outerwear` presisi rendah, hanya 0,4667;
- `topwear` cukup, tetapi 55 foto terprediksi sebagai aksesori.

Kesalahan terbanyak:

```text
bag -> accessories        60
topwear -> accessories    55
topwear -> outerwear      35
other -> accessories      28
one piece -> accessories  24
accessories -> other      22
one piece -> topwear      19
```

## 5. Kenapa 87,43 persen, bukan 94,34 persen

`94,34 persen` adalah model 9 kelas lama pada 5.051 foto dari tiga dataset.
`87,43 persen` adalah model 8 kelas sekarang pada 2.713 foto katalog.

Perbedaannya:

- jumlah kelas berbeda;
- daftar kelas berbeda;
- data test berbeda;
- distribusi kelas berbeda;
- model dan waktu training berbeda.

Jadi jangan menulis:

```text
Akurasi turun dari 94,34 menjadi 87,43.
```

Yang benar:

```text
Dua angka berasal dari eksperimen berbeda dan tidak dibandingkan langsung.
```

## 6. Batas validitas hasil 8 kelas

Hasil 87,43 persen sah sebagai **akurasi test set katalog**, dengan batas:

- masih in-domain, bukan foto kamera pengguna;
- test set dibuat ulang dari notebook dan seed 42;
- tidak ada log training 8 kelas yang membuktikan test split identik;
- tidak ada dedup MD5 pada split 8 kelas, hanya dedup ID produk;
- test set relatif seimbang, bukan distribusi alami pengguna;
- `outerwear` hanya 47 foto dan `one piece` 74 foto;
- tidak ada uji lintas perangkat.

Karena test set seimbang, accuracy 87,43 tidak otomatis menjadi akurasi pada
lemari pengguna yang didominasi atasan.

## 7. Threshold

Ambang aplikasi:

```text
recognizedThreshold = 0,70
confidentThreshold  = 0,97
```

Pada ambang 0,70:

| Ukuran | Nilai |
|---|---:|
| Pakaian lolos ambang | 87,48 persen |
| Akurasi pakaian yang lolos | 92,36 persen |
| Pakaian salah tetapi yakin | 156 |
| Bukan pakaian yang ditolak | 93,42 persen |

Trade-off:

- ambang rendah: lebih banyak pakaian diterima, lebih banyak salah;
- ambang tinggi: lebih sedikit salah, lebih banyak pakaian ditolak;
- pengguna bisa mengoreksi hasil secara manual.

## 8. Warna

Metode di aplikasi sekarang: CIELAB LCh.

Baseline dan hasil:

| Metode | 16 warna | 14 warna database |
|---|---:|---:|
| K-Means k=3 + CIELAB | 42,2 persen | 48,9 persen |
| LCh terkalibrasi | 71,1 persen | 73,3 persen |

Data: 45 foto pakaian nyata.

Kenapa LCh lebih baik:

- lebih dekat dengan persepsi warna kain;
- memisahkan netral dan kromatik;
- tidak mudah kacau oleh perubahan kecil RGB.

Batas:

- 45 foto terlalu kecil;
- belum ada holdout independen yang jelas;
- satu penilai;
- crop tengah-atas tidak cocok untuk semua jenis pakaian;
- warna ambigu masih salah;
- `multicolor` belum stabil.

Review warna 200 foto:

```text
terima : 88 (44 persen)
revisi : 111 (55,5 persen)
tolak  : 1 (0,5 persen)
```

## 9. MLP skor outfit

Model 3 memakai data Marqo/Polyvore, lisensi Apache-2.0.

```text
train : 4.232 outfit, 4.593 pasangan cocok
val   : 907 outfit, 993 pasangan cocok
test  : 908 outfit, 999 pasangan cocok
fitur : jenis + warna
target AUC : 0,75
```

Hasil test:

| Model | AUC | Hit@3 |
|---|---:|---:|
| MLP | 0,5701 | 38,24 persen |
| Random Forest | 0,5562 | 37,14 persen |
| Logistic Regression | 0,5334 | 33,73 persen |
| Tabel `ml_pair_score` | 0,5332 | 33,41 persen |
| Aturan harmoni | 0,5058 | 31,28 persen |
| Acak | 0,5000 | 30,00 persen |

Kesimpulan:

- MLP mengalahkan tabel dan aturan harmoni;
- MLP belum terbukti berbeda dari Random Forest;
- target 0,75 tidak tercapai;
- MLP belum dipakai di mobile;
- yang dipakai mobile adalah lookup tabel `ml_pair_score`.

Kenapa AUC rendah:

- fitur hanya jenis dan warna;
- tidak ada bahan, potongan, motif, atau style;
- banyak warna netral;
- negative sampling acak;
- distribusi Polyvore berbeda dari pengguna Sera-Z.

## 10. Segmenter

Status:

```text
model student : belum ada
integrasi     : belum ada
review        : 32 terima, 52 revisi, 16 tolak dari 100
```

Masalah:

- mask union menyatukan atasan dan bawahan;
- segmenter student belum dilatih;
- mask belum menjadi sumber utama warna;
- belum ada evaluasi IoU.

Jangan mengklaim segmenter sudah dipakai.

## 11. K-Means di Dart

Status: belum diimplementasikan.

Yang ada:

- ekstraksi warna LCh per piksel di Dart;
- K-Means dipakai di eksperimen Python.

Yang belum:

- K-Means di Dart;
- segmentasi pakaian;
- evaluasi 16 warna penuh di perangkat.

## 12. Rencana perbaikan

Prioritas ML:

1. kumpulkan foto lapangan;
2. dedup MD5 untuk test 8 kelas;
3. tambah data `one piece` dan `outerwear`;
4. uji hard negative untuk `accessories`, `bag`, dan `topwear`;
5. uji threshold per kelas;
6. validasi warna dengan holdout;
7. latih segmenter student;
8. integrasikan MLP hanya setelah ada peningkatan yang stabil.

## 13. Sumber

```text
ml/reports/dataset_summary.md
ml/reports/model1_test_summary.json
ml/reports/baseline_mobilenetv2_report.txt
ml/reports/validasi-warna-m62.md
ml/reports/model3_mlp_notebook_metrics.json
Pembagian Tugas/bukti-presentasi-2026-12-13/04-akurasi-katalog-8-kelas.md
```

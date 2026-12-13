# 02 - Angka ML, Penyebab, dan Solusi

Dokumen ini menjelaskan angka yang boleh dan tidak boleh dipakai. Setiap angka
punya sumber, batas, penyebab, dan rencana perbaikan.

## 1. Model klasifikasi aplikasi

| Item | Nilai | Status |
|---|---|---|
| Berkas | `assets/models/yolo11n_cls.tflite` | `PRIMER` |
| Ukuran | 6.184.812 byte (6,18 MB) | `PRIMER` |
| SHA-256 | `f87ee277f7bb4aa403a3f9ca5c2c3a16d79e887d2e0ab1b50cbe894a9ee9def7` | `PRIMER` |
| Label | 8 kelas | `PRIMER` |
| Input | `[1, 3, 224, 224]` float32 | `PRIMER` |
| Output | `[1, 8]` | `PRIMER` |

Label:

```text
accessories
bag
bottomwear
footwear
one piece
other
outerwear
topwear
```

Bukti:

```text
raw/model-info.txt
assets/models/labels.txt
lib/services/garment_classifier.dart
```

### Bukti yang ada untuk model 8 kelas

Model 8 kelas memiliki metadata ekspor dan sudah diuji pada test set katalog
8 kelas. Hasilnya: accuracy 87,43 persen, macro F1 79,65 persen, top-3 98,12
persen pada 2.713 foto. Rincian ada di `04-akurasi-katalog-8-kelas.md`.

Sumber:

```text
D:\Kuliah\Semester5\PBL\ml\runs\export_8kelas\metadata.json
raw/model-8-kelas-metadata.json
```

Isi validasi:

```text
samples                 : 6
same_top1_as_pt         : true
nchw_vs_nhwc_max_abs_diff: 2.1e-07
```

Arti:

- enam gambar uji paritas menghasilkan top-1 yang sama antara model PyTorch
  dan TFLite;
- perbedaan tensor NCHW dan NHWC sangat kecil;
- ini membuktikan kompatibilitas ekspor, bukan akurasi klasifikasi.

Yang tidak ada:

- evaluasi foto lapangan;
- evaluasi pada kondisi kamera pengguna;
- evaluasi lintas perangkat;
- bukti bahwa split test training 8 kelas identik dengan split yang dibuat
  ulang (tidak ada log training 8 kelas di repo).

### Kode evaluasi yang diperiksa

Folder Drive `164VwuFneEmz9qsrVkAiBTiWMc8JkDTzy` berisi:

```text
best.pt
tes_yolo_pt.py
test_dataset_Yolov11n.ipynb
hasil_tes_yolo/       (kosong)
validasi_warna_m62/   (kosong)
```

`tes_yolo_pt.py` dapat mengevaluasi `best.pt` 8 kelas dengan mode:

```text
python tes_yolo_pt.py --data <folder> --split test
```

Tetapi script itu menguji model PyTorch, bukan TFLite yang dipasang di
aplikasi. Tidak ada hasil evaluasi 8 kelas yang tersimpan di folder tersebut.

Notebook memiliki output akurasi `98,13 persen` pada 2.350 gambar, tetapi
labelnya 10 kelas lama:

```text
dress, long_pants, long_sleeve, other, outerwear,
shirt, shoes, shorts, skirt, tshirt
```

Angka itu tidak berlaku untuk model 8 kelas aplikasi.

Kode yang sesuai untuk aplikasi sudah ada di repo:

```text
ml/scripts/15_eval_pencocokan_jenis.py
```

Script itu:

- memuat `assets/models/yolo11n_cls.tflite`;
- memakai preprocessing yang meniru `preprocessForModel`;
- membaca folder `ml/data/raw/field_8kelas/<label>/`;
- menghasilkan accuracy, macro F1, top-3, confusion matrix, threshold sweep,
  dan daftar salah prediksi.

Laporan belum ada karena folder foto uji lapangan belum tersedia.

### Angka 94,34 persen

Angka ini **tidak berlaku untuk model 8 kelas yang terpasang di aplikasi**.

Sumber angka:

```text
ml/reports/model1_test_summary.json
ml/reports/model1_test_report.txt
ml/reports/model1-card.md
```

Model pada laporan tersebut adalah model 9 kelas:

```text
dress
long_pants
long_sleeve
outerwear
shirt
shoes
shorts
skirt
tshirt
```

Itu bukan label model aplikasi yang sekarang:

```text
accessories, bag, bottomwear, footwear,
one piece, other, outerwear, topwear
```

Jadi angka 94,34 persen harus ditulis sebagai:

```text
Akurasi model 9 kelas lama: 94,34 persen.
Akurasi model 8 kelas aplikasi: 87,43 persen pada test set katalog (2.713 foto).
```

### Penyebab angka 94,34 persen tinggi

- 5.051 gambar test.
- Sebagian besar data berasal dari katalog dengan latar bersih.
- Fashion Products menyumbang 66,9 persen data latih.
- Kelas shoes sangat mudah dan memiliki F1 0,999.
- Kelas minoritas justru lemah: long_sleeve F1 0,763; dress F1 0,799.

### Solusi untuk model 8 kelas

1. Jalankan evaluasi model 8 kelas dengan 5.051 test atau data lapangan.
2. Simpan `summary.json` baru untuk model 8 kelas.
3. Bandingkan 8 kelas dengan model 9 kelas lama.
4. Uji TFLite dengan preprocessing Dart, bukan Python.
5. Tambah foto lapangan per kelas, terutama accessories dan other.
6. Ukur latency di perangkat.
7. Jangan memakai angka 94,34 persen untuk model 8 kelas.

## 2. Warna

Sumber:

```text
ml/reports/validasi-warna-m62.md
ml/reports/val_warna_nyata.csv
ml/reports/hasil_evaluasi_warna_m62.csv
PR #75
```

### Angka

| Tahap | 16 warna aplikasi | 14 warna tabel ML |
|---|---:|---:|
| Baseline KMeans k=3 + CIELAB | 19/45 = 42,2% | 22/45 = 48,9% |
| Kalibrasi LCh | 32/45 = 71,1% | 33/45 = 73,3% |

Data uji: 45 foto pakaian nyata.

### Kenapa 71,1 persen

- Kalibrasi memakai crop dada.
- Filter latar putih dan kulit membantu.
- Klasifikasi CIELAB LCh lebih cocok daripada HSV untuk kain.
- Tetapi sampel hanya 45 foto.
- Belum jelas ada holdout independen; kalibrasi dan evaluasi berisiko memakai
  data yang sama.
- Hanya satu penilai.
- Warna ambigu seperti pink, putih, dan abu-abu sering salah.
- `multicolor` belum stabil.
- Crop dada kurang cocok untuk celana atau rok.

Contoh kesalahan dari CSV:

```text
pink  -> white
gray  -> white
navy  -> olive
gray  -> black
```

### Solusi warna

1. Pisahkan data kalibrasi dan data test.
2. Tambah minimal 100-300 foto berlabel.
3. Gunakan mask pakaian, bukan hanya crop tengah.
4. Uji HSV, LCh, dan KMeans pada split yang sama.
5. Tambah aturan multicolor berbasis dua cluster berbeda.
6. Petakan `other` ke warna terdekat.
7. Gunakan dua penilai untuk validasi akhir.
8. Simpan confusion matrix 16 dan 14 warna.

## 3. Review warna

Sumber:

```text
ai-context/rencana-setelah-jobsheet-04.md
review round 1 di Drive
```

Status sumber: `SEKUNDER` dan sebagian tidak ada di repo.

| Status | Jumlah | Persentase |
|---|---:|---:|
| Terima | 88 | 44% |
| Revisi | 111 | 55,5% |
| Tolak | 1 | 0,5% |
| Total | 200 | 100% |

### Kenapa 44 persen

- 197 dari 200 review memakai `center_crop`.
- Hanya 3 review memakai mask.
- Mask belum menjadi sumber utama.
- Threshold warna belum stabil.
- Catatan revisi/tolak banyak yang kosong.

### Solusi

- Review ulang dengan mask.
- Wajibkan catatan untuk revisi/tolak.
- Kelompokkan error per warna.
- Perbaiki warna yang paling sering salah.
- Jangan menaikkan angka dengan memilih sampel mudah.

## 4. Segmenter

Sumber:

```text
ai-context/rencana-setelah-jobsheet-04.md
review round 1 di Drive
```

Status: `BELUM` untuk model dan integrasi.

| Status | Jumlah | Persentase |
|---|---:|---:|
| Terima | 32 | 32% |
| Revisi | 52 | 52% |
| Tolak | 16 | 16% |
| Total | 100 | 100% |

### Kenapa 32 persen

- Mask union membuat atasan dan bawahan menyatu.
- Segmenter student belum dilatih.
- Folder `segmenter/` dan `keypoints/` kosong.
- Coverage mask belum tepat.
- Review belum memakai kriteria per-slot.

### Solusi

1. Buat mask multi-class: top, bottom, dress.
2. Audit mask per kelas.
3. Perbaiki morphology dan coverage.
4. Latih student U-Net.
5. Target IoU minimal 0,70.
6. Review ulang minimal 100 mask.
7. Integrasikan hanya setelah review lulus.

## 5. Model 3 MLP

Sumber:

```text
ml/reports/model3_mlp_notebook_metrics.json
PR #77
```

Data:

```text
Sumber       : Marqo/polyvore, Apache-2.0
Train        : 4.232 outfit, 4.593 pasangan cocok
Val          : 907 outfit, 993 pasangan cocok
Test         : 908 outfit, 999 pasangan cocok
Fitur        : jenis + warna
Target AUC   : 0,75
```

Hasil test:

| Model | AUC | Hit@3 |
|---|---:|---:|
| MLP | 0,5701 | 38,24% |
| Random Forest | 0,5562 | 37,14% |
| Logistic Regression | 0,5334 | 33,73% |
| Tabel `ml_pair_score` | 0,5332 | 33,41% |
| Aturan harmoni | 0,5058 | 31,28% |
| Acak | 0,5000 | 30,00% |

### Kenapa AUC hanya 0,570

- Fitur hanya jenis dan warna.
- Tidak ada bahan, potongan, motif, atau style.
- Banyak pakaian berwarna hitam, putih, atau abu-abu.
- Negative sampling memakai bawahan acak.
- Data train dan test berasal dari sumber yang sama.
- Distribusi Polyvore berbeda dari pengguna Sera-Z.
- Target 0,75 tidak tercapai.

### Solusi

1. Tambah fitur bahan, potongan, pola, dan style.
2. Gunakan hard negative, bukan acak saja.
3. Uji lintas dataset.
4. Tambah data pengguna nyata.
5. Bandingkan dengan type-aware embedding.
6. Kalibrasi skor.
7. Jangan integrasikan MLP ke mobile sebelum ada peningkatan yang stabil.

## 6. Tabel skor pasangan

`ml_pair_score` berisi 51.352 baris dan 14 warna. Aplikasi hanya melakukan
lookup. Tidak ada inferensi MLP saat runtime.

Masalah:

- tidak ada skrip generator di repo;
- hanya 14 warna;
- belum ada validasi 16 warna;
- skor bukan probabilitas.

Solusi:

- buat generator yang terdokumentasi;
- simpan versi model dan tanggal;
- buat tabel 16 warna setelah data penilaian tersedia;
- validasi dengan penilai manusia.

## 7. Kesimpulan angka ML

| Angka | Boleh diklaim? | Syarat |
|---|---|---|
| 94,34% | Tidak untuk app 8 kelas | Hanya untuk model 9 kelas lama |
| 87,43% | Ya, terbatas | Test katalog 2.713 foto, bukan lapangan |
| 42,2% | Ya | Baseline KMeans, 45 foto |
| 71,1% | Ya, terbatas | Pilot 45 foto, belum holdout kuat |
| 73,3% | Ya, terbatas | Mapping 14 warna, 45 foto |
| 44% review warna | Ya, terbatas | Review round 1, sumber tidak semua di repo |
| 32% segmenter | Ya, terbatas | Review round 1, model belum ada |
| AUC 0,570 | Ya | Notebook, bukan aplikasi |
| 51.352 skor | Ya | Jumlah baris tabel, bukan kualitas |
| 213 test | Ya | Bukan cakupan penuh |

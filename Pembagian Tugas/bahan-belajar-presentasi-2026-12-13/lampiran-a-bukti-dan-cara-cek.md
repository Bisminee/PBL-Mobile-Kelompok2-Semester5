# Lampiran A - Bukti dan Cara Cek

## 1. Lokasi bukti

```text
D:\Kuliah\Semester5\PBL-bukti\Pembagian Tugas\bukti-presentasi-2026-12-13\
```

Dokumen utama:

```text
README.md
01-build-test-dan-perangkat.md
02-ml-angka-dan-alasan.md
03-klaim-qa-dan-celah-bukti.md
04-akurasi-katalog-8-kelas.md
```

## 2. Bukti build

| Berkas | Isi |
|---|---|
| `raw/flutter-analyze.txt` | Hasil analyze |
| `raw/flutter-test.txt` | 213 test |
| `raw/device-info.txt` | APK 2019, SM-A325F, Android 13 |
| `raw/database-summary.txt` | Database v7 dan integritas |
| `raw/model-info.txt` | Model, hash, label |

Angka:

```text
analyze : bersih
test    : 213 lulus
APK     : 2019
device  : SM-A325F, Android 13, SDK 33
DB      : user_version 7
```

## 3. Bukti model

```text
model  : assets/models/yolo11n_cls.tflite
bytes  : 6.184.812
sha256 : f87ee277f7bb4aa403a3f9ca5c2c3a16d79e887d2e0ab1b50cbe894a9ee9def7
labels : 8 kelas
```

Label:

```text
accessories, bag, bottomwear, footwear,
one piece, other, outerwear, topwear
```

## 4. Bukti akurasi katalog

Perintah yang dipakai:

```powershell
D:\Kuliah\Semester5\PBL\ml\.venv\Scripts\python.exe `
  ml\scripts\15_eval_pencocokan_jenis.py `
  --field C:\Users\Bisma\AppData\Local\Temp\opencode\sera_katalog_8kelas_test `
  --model D:\Kuliah\Semester5\PBL-tflite-ui\assets\models\yolo11n_cls.tflite `
  --labels D:\Kuliah\Semester5\PBL-tflite-ui\assets\models\labels.txt `
  --out "Pembagian Tugas\bukti-presentasi-2026-12-13\raw\eval-katalog-8kelas"
```

Hasil:

```text
foto       : 2.713
accuracy   : 0,8743
macro F1   : 0,7965
top-3      : 0,9812
```

Berkas:

```text
raw/eval-katalog-8kelas/m6_4_pencocokan_jenis_summary.json
raw/eval-katalog-8kelas/m6_4_pencocokan_jenis_report.txt
raw/eval-katalog-8kelas/m6_4_pencocokan_jenis_confusion_matrix.png
raw/eval-katalog-8kelas/m6_4_pencocokan_jenis_threshold_sweep.csv
```

## 5. Bukti split

```text
raw/katalog-8kelas-split-info.json
raw/katalog-8kelas-manifest.csv
```

Ringkasan:

```text
valid images : 44.419
mapped       : 41.488
balanced     : 18.081
train        : 12.656
val          : 2.712
test         : 2.713
seed         : 42
max/class    : 3.000
```

Script pembuat test:

```text
tools/build_katalog_8kelas.py
```

Test asli tidak di-commit karena berisi ribuan foto. Manifest disimpan agar
daftar foto dapat diperiksa.

## 6. Cara cek cepat

1. Buka `raw/eval-katalog-8kelas/m6_4_pencocokan_jenis_report.txt`.
2. Cari baris `accuracy`.
3. Cocokkan dengan `summary.json`.
4. Cek jumlah foto di `n_foto`.
5. Cek label di `labels`.
6. Cek confusion matrix PNG.
7. Cek hash model di `raw/model-info.txt`.

## 7. Bukti QA

```text
raw/flutter-test.txt
raw/flutter-analyze.txt
raw/database-summary.txt
```

Status yang belum ada:

- Firestore Console;
- offline notification di perangkat;
- field test;
- multi-perangkat;
- deploy rules;
- latency formal.

## 8. Aturan bukti

- Jangan mengubah angka di laporan.
- Jangan memakai 94,34 untuk model 8 kelas.
- Jangan memakai 87,43 sebagai akurasi lapangan.
- Jangan menyebut test katalog sebagai test pengguna.
- Jangan meng-commit foto, UID, email, atau database pengguna.
- Jangan meng-commit `google-services.json`.

## 9. Perbedaan branch

APK 2019:

```text
branch: fix/remove-color-reading
commit: 3d08182
DB    : v7
```

Source acuan bukti:

```text
dev 51cc7bc
```

Branch lokal `PBL-tflite-ui` dapat memuat kode v9. Itu bukan APK yang diuji.
Jangan mencampur keduanya.

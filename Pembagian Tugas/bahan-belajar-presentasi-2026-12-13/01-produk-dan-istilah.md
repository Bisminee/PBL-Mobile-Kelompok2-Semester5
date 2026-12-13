# 01 - Produk dan Istilah

## 1. Apa itu Sera-Z

Sera-Z adalah aplikasi mobile Flutter untuk membantu pengguna menilai dan
mencocokkan pakaian.

Alur intinya:

```text
foto pakaian
-> klasifikasi jenis pakaian
-> ekstraksi warna dominan
-> cari formalitas dan style
-> hitung skor kecocokan
-> tampilkan rekomendasi outfit
```

Semua model klasifikasi berjalan di perangkat memakai TFLite. Foto tidak dikirim
ke server untuk dideteksi.

## 2. Masalah yang diselesaikan

Orang sering sulit menentukan:

- ini atasan, bawahan, dress, jaket, sepatu, tas, atau aksesori;
- warna dominannya apa;
- cocok atau tidak dengan pakaian lain;
- outfit apa yang bisa dipakai dari lemari sendiri.

Sera-Z menjawab dengan tiga lapisan:

| Lapisan | Fungsi |
|---|---|
| Model 1 | Mengenali jenis pakaian dari foto |
| Modul 2 | Mengambil warna dominan |
| Model 3 | Memberi skor kecocokan dan rekomendasi |

## 3. Alur layar

```text
Splash
-> Onboarding
-> Login / Sign Up
-> Home dan Lemari
-> Kamera atau Galeri
-> Preview dan Crop
-> Analyzing
-> Detection Result
-> Rekomendasi
-> Detail Outfit
-> Profil
```

Fitur yang tampil:

- scan pakaian dari kamera atau galeri;
- crop foto;
- koreksi jenis pakaian jika model salah;
- koreksi warna;
- simpan pakaian ke lemari;
- edit atribut pakaian;
- rekomendasi maksimal tiga outfit per atasan atau bawahan;
- simpan outfit;
- lihat detail outfit tersimpan;
- tekan lama outfit untuk lihat, edit, atau hapus;
- preferensi lokal dari outfit tersimpan;
- login Google dan profil pengguna.

Fitur yang sudah dihapus:

- Admin Panel;
- panduan “Cara membaca” di detail outfit.

## 4. Delapan kelas model

Model aplikasi sekarang punya 8 label:

| Label | Contoh isi |
|---|---|
| `topwear` | kaos, kemeja, atasan, sweater |
| `bottomwear` | celana, rok, legging |
| `one piece` | dress, jumpsuit, romper |
| `outerwear` | jaket, blazer, mantel |
| `footwear` | sepatu, sandal |
| `accessories` | topi, jam, ikat pinggang, perhiasan |
| `bag` | tas |
| `other` | bukan pakaian, misalnya meja, laptop, tangan |

Delapan label ini berbeda dari model lama 9 kelas:

```text
dress, long_pants, long_sleeve, outerwear, shirt,
shoes, shorts, skirt, tshirt
```

Karena berbeda, angka akurasi model lama tidak boleh dipakai untuk model baru.

## 5. Istilah yang harus dipahami

### Jenis pakaian

`garment` berarti benda yang dikenakan, termasuk pakaian, sepatu, tas, dan
aksesori.

`slot` adalah posisi pemakaian:

```text
top, bottom, onepiece, shoes, outer, bag
```

`one piece` mengisi slot atasan dan bawahan sekaligus. `outerwear` adalah
lapisan luar seperti jaket. `accessories` adalah aksesori selain tas.

### Klasifikasi

`confidence` adalah nilai keyakinan model untuk prediksi teratas, 0 sampai 1.
Confidence bukan jaminan benar. Model bisa yakin tetapi salah.

`top-1` adalah prediksi pertama. `top-3` adalah tiga prediksi teratas. Aplikasi
menyimpan tiga alternatif agar pengguna bisa mengoreksi.

`recognizedThreshold` adalah ambang 0,70. Di bawah ambang itu hasil dianggap
tidak cukup jelas dan aplikasi menampilkan layar “Pakaian tidak terdeteksi”.

`confidentThreshold` adalah ambang 0,97. Di atas ambang itu hasil dianggap
sangat yakin, tetapi angkanya tetap bukan probabilitas yang terkalibrasi
sempurna.

`accuracy` adalah proporsi prediksi teratas yang benar.

`macro F1` adalah rata-rata F1 tiap kelas tanpa memperhatikan jumlah sampel.
Macro F1 lebih adil untuk kelas kecil.

`test set` adalah data yang tidak dipakai untuk melatih model.

`in-domain` berarti data uji masih dari sumber yang mirip data latih. Test
katalog Sera-Z termasuk in-domain.

`field test` berarti foto dari kamera pengguna sehari-hari. Sera-Z belum punya
field test untuk model 8 kelas.

### Warna

`warna dominan` adalah keluarga warna yang paling banyak muncul di area pakaian,
bukan warna latar.

`CIELAB LCh` adalah ruang warna yang memisahkan terang, kroma, dan hue. Sera-Z
memakai LCh untuk memetakan piksel ke 16 keluarga warna internal.

`14 warna database` adalah versi warna yang dipakai tabel ML di SQLite:
`ml_pair_score`, `ml_formality`, dan `ml_style`.

`K-Means` adalah metode clustering untuk mengambil beberapa warna utama. K-Means
di Dart belum diimplementasikan; versi Python dipakai untuk eksperimen.

### Outfit

`formality` adalah tingkat formalitas: casual, semi formal, formal.

`style` adalah gaya: casual, sporty, formal, vintage, streetwear, dan lainnya.

`pair score` adalah skor kecocokan antara dua item. Skor berasal dari tabel
`ml_pair_score`, bukan inferensi MLP saat runtime.

`outfit` adalah kumpulan item untuk satu tampilan.

`preference` adalah metadata preferensi yang diturunkan dari outfit tersimpan:
warna favorit, formalitas, style, dan slot yang sering dipakai.

### Mobile dan data

`TFLite` adalah format model TensorFlow Lite untuk perangkat mobile.

`on-device` berarti inferensi berjalan di HP, bukan di server.

`NCHW` adalah urutan tensor: channel, height, width. Model Sera-Z memakai
`[1, 3, 224, 224]`.

`EXIF` adalah metadata rotasi foto kamera. Tanpa koreksi EXIF, foto vertikal
bisa terbaca miring.

`SQLite` adalah database lokal aplikasi.

`Firebase Auth` menangani login Google.

`Firestore` menyimpan dokumen pengguna dan metadata preferensi. Lemari, foto,
dan outfit tidak disimpan di Firestore.

`rules` adalah aturan keamanan Firestore yang menentukan siapa boleh membaca
atau menulis dokumen.

## 6. Apa yang sudah dan belum

Sudah:

- model 8 kelas berjalan on-device;
- klasifikasi 8 kelas diuji pada 2.713 foto katalog;
- ekstraksi warna LCh di aplikasi;
- skor pasangan dari database;
- rekomendasi outfit;
- penyimpanan lokal per akun;
- edit atribut dan hapus item;
- preferensi lokal dari outfit;
- sinkronisasi metadata preferensi secara kode;
- Admin Panel dihapus.

Belum:

- field test model 8 kelas;
- bukti penulisan Firestore nyata;
- uji offline notification di perangkat;
- segmenter pakaian;
- K-Means di Dart;
- MLP di runtime mobile;
- database v9 di APK dev.

## 7. Cara menjelaskan produk

Versi 30 detik:

```text
Sera-Z membantu pengguna menilai pakaian dari foto. Aplikasi mendeteksi jenis
dan warna pakaian secara on-device, lalu memberi skor dan rekomendasi outfit
dari lemari pengguna. Data pakaian tetap lokal; Firebase hanya untuk login dan
metadata preferensi.
```

Versi 2 menit:

```text
Masalahnya, menilai kecocokan pakaian masih manual. Sera-Z memotret pakaian,
mengenali 8 kelas jenis pakaian dengan YOLO11n-cls TFLite, mengambil warna
dominan dengan LCh, lalu mencocokkan item dengan tabel skor dan aturan harmoni.
Pengguna bisa menyimpan item ke lemari, mengoreksi hasil model, menyimpan
outfit, dan melihat rekomendasi. Model berjalan di HP, jadi tidak perlu upload
foto. Batasnya, akurasi baru diuji pada katalog, belum pada foto lapangan.
```

## 8. Kalimat yang harus dihindari

Jangan bilang:

```text
Sera-Z sudah bisa mengenali semua pakaian dengan akurasi 94 persen.
```

Bilang:

```text
Model 8 kelas mencapai 87,43 persen pada test set katalog. Model 9 kelas lama
memiliki angka 94,34 persen pada test set berbeda, jadi tidak bisa dibandingkan
langsung.
```

Jangan bilang:

```text
Semua data sudah tersimpan di cloud.
```

Bilang:

```text
Lemari dan foto tersimpan lokal. Firebase hanya menyimpan login dan metadata
preferensi; bukti penulisan ke Firestore belum diverifikasi.
```

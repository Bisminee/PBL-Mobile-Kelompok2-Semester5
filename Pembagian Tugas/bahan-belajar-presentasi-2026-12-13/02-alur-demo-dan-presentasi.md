# 02 - Alur Demo dan Presentasi

## 1. Tujuan presentasi

Tiga dosen akan menilai tiga sisi:

| Dosen | Yang ingin dilihat |
|---|---|
| Machine Learning | Dataset, model, metrik, alasan, keterbatasan |
| Mobile Development | Arsitektur, integrasi model, data, Firebase |
| QA/QC | Bukti uji, bug, klaim, risiko |

Karena itu presentasi tidak boleh hanya demo UI. Setiap fitur yang didemokan
harus punya penjelasan teknis dan batas klaim.

## 2. Susunan 12 menit

| Waktu | Bagian | Isi |
|---:|---|---|
| 1 menit | Pembuka | Masalah dan solusi |
| 1 menit | Produk | Alur pengguna dan fitur utama |
| 4 menit | Demo | Scan, hasil, lemari, outfit |
| 2 menit | Mobile | Flutter, TFLite, SQLite, Firebase |
| 2 menit | ML | Dataset, model 8 kelas, akurasi |
| 1 menit | QA | Test, bug, bukti |
| 1 menit | Penutup | Keterbatasan dan rencana |

## 3. Susunan 5 menit

1. Pembuka 30 detik.
2. Demo scan sampai hasil 2 menit.
3. Arsitektur mobile 45 detik.
4. ML dan akurasi 45 detik.
5. QA dan batas klaim 30 detik.
6. Penutup 30 detik.

## 4. Naskah pembuka

```text
Sera-Z adalah aplikasi Flutter yang membantu pengguna menilai pakaian dari foto.
Aplikasi mendeteksi jenis dan warna pakaian secara on-device, lalu memberi skor
kecocokan dan rekomendasi outfit dari lemari pengguna. Kami akan menunjukkan
demo, arsitektur, hasil model, dan bukti pengujiannya.
```

Jangan mulai dengan daftar fitur. Mulai dengan masalah pengguna.

## 5. Demo utama

Persiapan sebelum masuk ruangan:

- APK build 2019 sudah terpasang;
- akun demo sudah login;
- lemari memiliki minimal satu atasan dan satu bawahan;
- minimal satu outfit sudah tersimpan;
- kamera diizinkan;
- internet tersedia untuk login;
- baterai cukup;
- aplikasi tidak dalam keadaan onboarding ulang.

Urutan demo:

1. Buka aplikasi dan tunjukkan Home.
2. Buka tab Lemari.
3. Pilih satu item untuk menunjukkan detail dan edit atribut.
4. Tekan tombol scan.
5. Pilih kamera atau galeri.
6. Ambil foto pakaian dengan latar sederhana.
7. Crop jika perlu.
8. Tunggu Analyzing.
9. Tunjukkan hasil deteksi:
   - jenis pakaian;
   - confidence;
   - warna dominan;
   - formalitas;
   - style;
   - tiga alternatif.
10. Simpan item ke lemari.
11. Buka rekomendasi outfit.
12. Tunjukkan maksimal tiga outfit per atasan atau bawahan.
13. Simpan satu outfit.
14. Buka detail outfit.
15. Tekan lama outfit untuk menunjukkan menu lihat, edit, dan hapus.
16. Buka Profil untuk menunjukkan tidak ada Admin Panel.

Jika waktu sempit, lewati langkah 3, 7, dan 15.

## 6. Demo cadangan

### Kamera gagal

Tetap tenang, jelaskan:

```text
Kamera sedang tidak tersedia di perangkat ini. Saya lanjutkan dengan galeri,
karena jalur preprocessing dan inferensinya sama.
```

Gunakan foto dari galeri.

### Model gagal memuat

Jangan mengulang demo berkali-kali. Tunjukkan bukti:

```text
Model dan hasil pengujian sudah kami simpan di paket bukti. Saya akan
menjelaskan hasilnya dari laporan.
```

Buka `04-akurasi-katalog-8-kelas.md`.

### Internet mati

Login dan Firestore tidak bisa dipakai. Jelaskan:

```text
Lemari, foto, dan outfit tetap lokal. Internet hanya dibutuhkan untuk login dan
sinkronisasi metadata preferensi. Uji offline di perangkat belum kami jalankan,
jadi bagian itu kami nyatakan belum terbukti.
```

### Perangkat mati

Gunakan screenshot atau laporan bukti. Jangan meminjam perangkat tanpa
persiapan.

### Firebase bermasalah

Jangan membuka Console jika rules belum diverifikasi. Cukup katakan:

```text
Bukti penulisan ke Firestore belum tersedia. Yang sudah ada adalah kode,
unit test, dan konfigurasi. Kami tidak mengklaim sudah teruji di server.
```

## 7. Penjelasan arsitektur saat demo

Urutan data:

```text
foto
-> preprocessForModel (EXIF, resize, crop, NCHW)
-> TFLite YOLO11n-cls
-> label dan confidence
-> extractColor LCh
-> lookup ml_formality dan ml_style
-> skor pasangan
-> rekomendasi outfit
```

Kalimat yang bisa dipakai:

```text
Semua langkah deteksi berjalan di HP. Setelah model mengeluarkan label dan
confidence, aplikasi mengambil warna dominan, lalu membaca tabel formalitas,
style, dan skor pasangan dari SQLite. Tidak ada foto yang dikirim ke server.
```

## 8. Penjelasan ML saat demo

Jangan hanya menyebut angka. Sebut konteksnya:

```text
Model yang dipakai adalah YOLO11n-cls 8 kelas, ukuran 6,18 MB. Pada test set
katalog 2.713 foto, akurasinya 87,43 persen, macro F1 79,65 persen, dan top-3
98,12 persen. Ini test katalog, bukan foto lapangan.
```

Jika ditanya 94,34 persen:

```text
Angka itu milik model 9 kelas lama dengan 5.051 foto test dari tiga dataset.
Model yang sekarang memiliki 8 kelas dan test set berbeda, jadi tidak bisa
dipakai langsung.
```

## 9. Penjelasan QA saat demo

Sebutkan tiga tingkat bukti:

| Tingkat | Contoh |
|---|---|
| Otomatis | 213 test lulus, analyze bersih |
| Manual | APK 2019 berjalan di SM-A325F |
| Belum | Firestore nyata, offline notification, field test |

Kalimat:

```text
Kami membedakan bukti otomatis, bukti perangkat, dan klaim yang belum diuji.
Yang belum diuji tidak kami sebut sudah berhasil.
```

## 10. Penutup

```text
Sera-Z sudah menunjukkan alur utama dari foto sampai rekomendasi. Model 8 kelas
mencapai 87,43 persen pada test katalog. Keterbatasan kami adalah belum adanya
field test, bukti Firestore nyata, dan segmenter. Langkah berikutnya adalah
mengumpulkan foto lapangan, menguji sinkronisasi, dan memperbaiki kelas yang
lemah.
```

## 11. Pembagian bicara

Semua anggota harus bisa menjawab semua bagian. Pembagian pembicara hanya untuk
kelancaran:

- pembicara 1 membuka dan menjelaskan produk;
- pembicara 2 memegang demo;
- pembicara 3 menjelaskan arsitektur, ML, dan QA;
- semua anggota boleh mengambil pertanyaan.

Jangan membuat aturan “hanya PIC ML yang boleh menjawab ML”. Dosen bisa
menanyakan hal yang sama ke siapa pun.

## 12. Checklist sebelum presentasi

- [ ] APK 2019 terpasang.
- [ ] Akun demo login.
- [ ] Minimal satu atasan dan satu bawahan ada di lemari.
- [ ] Minimal satu outfit tersimpan.
- [ ] Kamera dan galeri diizinkan.
- [ ] Internet tersedia.
- [ ] Baterai cukup.
- [ ] File bukti bisa dibuka offline.
- [ ] Angka 87,43 dan 94,34 tidak tertukar.
- [ ] Tidak ada klaim Firebase yang belum diuji.
- [ ] Tidak ada klaim segmenter terintegrasi.
- [ ] Tidak ada klaim v9 aktif di APK.

## 13. Kesalahan presentasi yang harus dihindari

- Menyebut 94,34 sebagai akurasi aplikasi.
- Menyebut akurasi katalog sebagai akurasi foto pengguna.
- Menyebut Firebase sudah tersinkron tanpa bukti Console.
- Menyebut database v9 padahal APK memakai v7.
- Menyebut segmenter sudah dipakai.
- Menyebut MLP sudah berjalan di mobile.
- Menyebut “semua sudah diuji” padahal ada empat kasus black-box lama yang
  belum dijalankan ulang.

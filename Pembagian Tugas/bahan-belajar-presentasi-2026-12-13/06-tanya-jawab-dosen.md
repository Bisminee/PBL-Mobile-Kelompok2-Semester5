# 06 - Tanya Jawab Dosen

Jawab singkat, sebut angka dan batasnya. Jika tidak tahu, katakan belum diuji.

## A. Machine Learning

### 1. Kenapa memakai 8 kelas, bukan 9 kelas?

Karena kebutuhan aplikasi sekarang adalah kategori fungsional: atasan, bawahan,
one piece, outerwear, alas kaki, tas, aksesori, dan bukan pakaian. Model 9 kelas
lama lebih rinci, tetapi tidak dipakai aplikasi sekarang. Dua model tidak boleh
dicampur.

### 2. Apa akurasi model yang dipakai sekarang?

87,43 persen pada test set katalog 2.713 foto. Macro F1 79,65 persen, top-3
98,12 persen. Ini bukan akurasi foto lapangan.

### 3. Kenapa tidak memakai angka 94,34 persen?

Karena 94,34 persen milik model 9 kelas lama pada 5.051 foto dari tiga dataset.
Model sekarang 8 kelas dan diuji pada test set berbeda.

### 4. Kenapa akurasinya lebih rendah dari 94,34?

Tidak bisa dibandingkan langsung. Kelas, data test, distribusi, dan modelnya
berbeda. Model 8 kelas juga punya kelas sulit seperti `one piece` dan
`outerwear`.

### 5. Apa arti accuracy 87,43 persen?

Dari 2.713 foto, sekitar 2.372 prediksi top-1 benar. Angka ini berlaku untuk
test katalog, bukan semua foto pengguna.

### 6. Kenapa memakai macro F1?

Karena macro F1 memberi bobot yang sama ke setiap kelas. Kalau hanya memakai
accuracy, kelas besar seperti `topwear` bisa menutupi kelas kecil yang buruk.

### 7. Kelas mana yang paling lemah?

`one piece` dengan recall 29,73 persen dan F1 0,4314. `outerwear` juga lemah
dengan precision 0,4667 dan F1 0,5738. Sampel keduanya kecil: 74 dan 47 foto.

### 8. Kenapa `accessories` sering salah?

Recall-nya tinggi 0,9178, tetapi precision 0,6804. Model sering memprediksi
`accessories` untuk kelas lain. Dari kesalahan, 194 prediksi salah mengarah ke
`accessories`.

### 9. Apakah test set seimbang?

Relatif seimbang untuk kelas besar, tetapi tidak sepenuhnya. `accessories`,
`bag`, `footwear`, dan `topwear` masing-masing 450; `one piece` 74; `outerwear`
47. Karena itu accuracy keseluruhan tidak sama dengan distribusi pengguna.

### 10. Apakah ada data leakage?

Pada pipeline 9 kelas ada dedup MD5. Pada split 8 kelas yang dibuat ulang, hanya
ada dedup ID produk, belum dedup MD5. Ini keterbatasan yang harus disebut.
Selain itu, tidak ada log training 8 kelas yang membuktikan split test identik.

### 11. Apakah model overfitting?

Belum bisa disimpulkan tanpa kurva training 8 kelas. Yang terlihat: performa
katalog cukup, tetapi kelas kecil lemah. Evaluasi field belum ada.

### 12. Kenapa memakai YOLO11n-cls?

Model kecil, punya bobot pretrained ImageNet, bisa fine-tuning, dan bisa
diekspor ke TFLite. Baseline MobileNetV2 pada eksperimen 9 kelas mendapat
akurasi 89,4 persen, sedangkan YOLO 9 kelas 94,34 persen. Untuk 8 kelas belum
ada baseline MobileNetV2.

### 13. Apa itu top-3 accuracy 98,12 persen?

Persentase foto yang jawaban benarnya ada di tiga prediksi teratas. Aplikasi
menampilkan tiga alternatif agar pengguna bisa memilih. Top-3 tinggi tidak
berarti top-1 benar.

### 14. Kenapa ambang 0,70?

Untuk menolak foto yang modelnya tidak yakin. Di bawah 0,70 aplikasi menampilkan
“Pakaian tidak terdeteksi”. Pakaian yang lolos ambang memiliki akurasi 92,36
persen, tetapi 156 foto salah tetap lolos.

### 15. Kenapa ada ambang 0,97?

Untuk menandai prediksi yang sangat yakin. Angka ini berasal dari 661 gambar
uji: confidence di atas 0,97 akurat sekitar 94,5 persen, di bawahnya sekitar 57
persen. Karena threshold ditentukan dari data uji yang sama, angkanya sedikit
optimistis.

### 16. Bagaimana metode warna?

Aplikasi memakai CIELAB LCh. Baseline K-Means + CIELAB mendapat 42,2 persen pada
16 warna; LCh terkalibrasi mendapat 71,1 persen pada 45 foto. Untuk 14 warna
database, LCh 73,3 persen. Sampelnya masih kecil.

### 17. Kenapa warnanya belum sempurna?

Karena crop tengah-atas tidak cocok untuk semua pakaian, warna ambigu sulit,
dan `multicolor` belum stabil. Belum ada holdout independen dan baru satu
penilai.

### 18. Apakah K-Means dipakai di aplikasi?

Belum. K-Means ada di eksperimen Python. Aplikasi memakai ekstraksi LCh per
piksel. K-Means di Dart belum diimplementasikan.

### 19. Bagaimana hasil MLP?

AUC 0,5701 dan hit@3 38,24 persen pada 999 pasangan test. MLP mengalahkan tabel
skor dan aturan harmoni, tetapi belum terbukti berbeda dari Random Forest. Target
AUC 0,75 tidak tercapai, dan MLP belum dipakai di aplikasi.

### 20. Apakah segmenter sudah dipakai?

Belum. Belum ada model student, belum ada integrasi, dan review mask masih 32
persen terima. Jangan mengklaim segmenter sudah berjalan.

### 21. Apakah dataset legal?

Clothing Dataset Full CC0, Fashion Product Images MIT, Carousell MIT, dan
Polyvore untuk eksperimen MLP berlisensi Apache-2.0. Dataset non-komersial tidak
dipakai.

### 22. Apa langkah perbaikan ML berikutnya?

Tambah foto lapangan, perbaiki kelas `one piece` dan `outerwear`, dedup MD5,
uji hard negative, validasi warna dengan holdout, lalu latih segmenter.

## B. Mobile Development

### 23. Bagaimana arsitektur aplikasinya?

Flutter dengan Riverpod sebagai state, go_router untuk navigasi, service untuk
kamera/klasifikasi/warna/outfit/database, dan SQLite untuk data lokal. Firebase
hanya untuk Auth dan metadata preferensi.

### 24. Bagaimana model berjalan di HP?

Model TFLite dimuat dari aset, preprocessing foto dilakukan di isolate,
inferensi berjalan di TFLite, lalu hasil top-3 dikembalikan. Tidak ada upload
foto ke server.

### 25. Kenapa memakai NCHW?

Karena model hasil ekspor memakai layout NCHW dan preprocessing Flutter menyusun
tensor dengan urutan channel-height-width. Model akan salah kalau urutannya
tertukar.

### 26. Bagaimana menangani rotasi foto?

Memakai `bakeOrientation` dari package image. Tanpa itu, foto kamera vertikal
bisa terbaca miring dan hasil klasifikasi turun.

### 27. Apa yang disimpan lokal dan apa yang di cloud?

Lokal: foto, lemari, outfit, riwayat, preferensi. Cloud: login dan metadata
preferensi di Firestore. Bukan foto atau seluruh outfit.

### 28. Apakah Firebase sudah terbukti?

Login Google sudah teruji di perangkat. Penulisan Firestore, rules, dan
sinkronisasi offline belum punya bukti primer. Kami belum mengklaim itu.

### 29. Kenapa database APK v7, sedangkan kode lokal v9?

APK 2019 dibangun dari dev yang masih v7. Branch lokal v9 belum masuk APK.
Karena itu fitur v9 seperti outfit multi-item tidak boleh diklaim aktif.

### 30. Kenapa preferensi akun demo kosong?

Karena preferensi diturunkan dari outfit tersimpan, dan akun tersebut belum
punya outfit. Ini bukan kegagalan upload.

### 31. Bagaimana keamanan data?

Data pakaian tetap di perangkat. Firestore rules harus membatasi akses per uid.
File `google-services.json`, API key, database pengguna, dan foto asli tidak
boleh di-commit.

### 32. Apakah ada Admin Panel?

Tidak. Admin Panel dihapus pada PR #86 dan ada test yang memastikan tidak
muncul di profil.

### 33. Bagaimana performa aplikasi?

Model 6,18 MB, input 224 x 224, preprocessing di isolate, dan database sekitar
5 MB. Latency formal belum diukur. Jangan mengklaim angka latency tanpa data.

### 34. Bagaimana jika model salah?

Pengguna bisa mengoreksi jenis pakaian dan warna. Hasil manual dianggap sah
karena pengguna sudah memilih, tetapi confidence model tidak lagi berlaku.

## C. QA/QC

### 35. Berapa test yang lulus?

213 test, dan `flutter analyze` bersih. Itu bukan bukti semua alur perangkat
berjalan.

### 36. Apakah sudah diuji di perangkat?

APK 2019 sudah berjalan di SM-A325F Android 13. Uji perangkat lain belum ada.

### 37. Apakah black-box 25/34 masih berlaku?

Tidak otomatis. Itu dari dev lama 0c49028 dengan 201 test. Beberapa bug sudah
diperbaiki, tetapi laporan belum dijalankan ulang pada build 2019.

### 38. Apa bukti yang belum ada?

Firestore nyata, offline notification, field test, lintas perangkat, deploy
rules, dan uji hapus akun di server.

### 39. Bagaimana Anda mencegah klaim berlebihan?

Setiap klaim diberi status: primer, sekunder, terbatas, belum, atau tidak
berlaku. Angka tanpa sumber tidak dipakai.

### 40. Apa risiko terbesar presentasi ini?

Angka katalog bisa disalahartikan sebagai performa lapangan. Kami akan
menyebutnya sebagai akurasi test set katalog dan menyebut keterbatasannya.

## D. Jawaban aman jika tidak tahu

```text
Itu belum kami ukur. Yang kami punya baru [sebut bukti]. Saya tidak mau
mengklaim lebih dari itu.
```

```text
Untuk pertanyaan itu, saya perlu cek ke bukti mentah dulu. Yang bisa saya
pastikan sekarang adalah [angka/fakta yang ada].
```

```text
Itu ada di rencana, tetapi belum diimplementasikan.
```

Jangan menjawab dengan tebakan angka.

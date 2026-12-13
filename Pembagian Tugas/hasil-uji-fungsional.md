# Hasil Uji Fungsional Black-Box (E9.2, M4.1)

Versi: 1.0
Tanggal: 12 Desember 2026
Penguji: Ahmad Falahi
Acuan: `Pembagian Tugas/qa-plan.md` versi 1.0

## 1. Ringkasan

Dari 34 kasus: **25 lulus, 5 gagal, 4 belum**.

Semua kasus dijalankan di ponsel fisik Samsung Galaxy A26. Alur utama sudah
berjalan dari awal sampai akhir: login Google, foto atau galeri, deteksi, simpan
ke lemari, rekomendasi, detail, simpan outfit, dan riwayat. Deteksi dan simpan
pakaian juga tetap berjalan tanpa internet.

Yang perlu diperbaiki lebih dulu:

1. **BUG-04 (tinggi)**: layar merah setelah menutup dialog Edit Profil atau
   Edit outfit.
2. **BUG-11 (tinggi)**: akun tidak bisa dihapus karena aturan Firestore.
3. **BUG-02 (tinggi)**: onboarding tampil lagi setiap kali aplikasi dibuka,
   termasuk untuk pengguna yang sudah login.
4. **BUG-01, BUG-05, BUG-06 (sedang)**.

## 2. Lingkungan

| Item | Keterangan |
|---|---|
| Build | APK debug dari `dev` commit `0c49028` (PR #73) |
| Perangkat | Samsung Galaxy A26 (SM-A266B), Android 17, 1080 x 2340, 450 dpi |
| Akun Google | Akun utama penguji dan satu akun kedua (khusus TC-06 dan TC-26) |
| Firebase | `google-services.json` proyek `sera-z`; SHA-1 debug laptop penguji sudah terdaftar |
| Foto uji | 7 foto contoh: kaos, atasan biru, celana, rok, rok yang digelapkan, meja, dan sepatu. Disimpan di folder khusus uji di ponsel. Bukan foto lapangan |
| Test otomatis | `flutter analyze` bersih, `flutter test` 201 test lulus |

Layar ponsel ini kadang menerima sentuhan sendiri. Karena itu sentuhan fisik
direkam selama uji, dan hasil hanya dicatat bila tidak ada sentuhan liar selama
kasus dijalankan. Bila sentuhan liar muncul, kasus diulang.

## 3. Status eksekusi

Keterangan status:

- **Lulus**: hasil sesuai harapan. Bila ada bug kecil yang tidak menggagalkan
  kasus, bug itu disebut di kolom Catatan.
- **Gagal**: hasil berbeda dari harapan.
- **Belum**: belum bisa dijalankan atau belum selesai. Alasannya ditulis di kolom
  Catatan.

| ID | Skenario | Status | Catatan |
|---|---|---|---|
| TC-01 | Login Google berhasil | Lulus | Masuk ke Home; nama, email, dan foto tampil di Profil |
| TC-02 | Login dibatalkan | Lulus | Tetap di Login tanpa error |
| TC-03 | Tanpa internet saat login | Gagal | Login dicoba dengan Wi-Fi dan data mati: kembali ke Login tanpa pesan (BUG-01) |
| TC-04 | Sesi bertahan | Gagal | Sesi login tersimpan (setelah Lewati langsung masuk Home tanpa login ulang), tetapi aplikasi tidak langsung membuka Home karena onboarding tampil dulu (BUG-02) |
| TC-05 | Logout | Lulus | Kembali ke Login; tombol kembali tidak membuka halaman privat; setelah ditutup paksa tetap di Login |
| TC-06 | Hapus akun | Gagal | Dengan akun kedua: muncul "Gagal menghapus akun. Coba lagi." karena Firestore menolak penghapusan (BUG-11) |
| TC-07 | Hapus akun dibatalkan | Lulus | Dialog tertutup, akun dan profil tetap ada |
| TC-08 | Tambah item | Lulus | Rencana uji menyebut tambah manual, tetapi aplikasi tidak punya formulir manual. Jadi diuji lewat alur tambah yang ada: kaos, celana, dan rok ditambah lewat foto dan galeri, jenis dan warna bisa dikoreksi sebelum disimpan, lalu item tampil di Lemari |
| TC-09 | Thumbnail tampil | Lulus | Tampil di Lemari dan Home. Placeholder tanpa foto belum dicek |
| TC-10 | Filter kategori | Lulus | Atasan, Bawahan, dan Sepatu (kosong) sesuai |
| TC-11 | Hapus item | Lulus | Berhasil dari menu tekan lama dan dari halaman detail |
| TC-12 | Data bertahan | Lulus | 3 item tetap ada setelah aplikasi ditutup paksa |
| TC-13 | Lemari kosong | Lulus | Pesan lemari kosong tampil dan tombol kamera di menu bawah tersedia untuk menambah item. Teks pesannya masih menyebut tombol "+" yang tidak ada (BUG-09, rendah) |
| TC-14 | Izin kamera ditolak | Lulus | Setelah izin ditolak, pesan dan tombol Buka Pengaturan tampil dan berfungsi, aplikasi tidak crash. Dialog izin masih muncul dua kali sebelum pesan tampil (BUG-05, sedang) |
| TC-15 | Ambil foto | Lulus | Pratinjau kamera asli tampil dan foto bisa diambil |
| TC-16 | Ganti kamera | Lulus | Kamera belakang terbuka lebih dulu; berpindah ke depan dan kembali |
| TC-17 | Objek bukan pakaian | Gagal | Keterbatasan model, lihat bagian 5. Pesan "Pakaian tidak terdeteksi" sendiri berfungsi bila kemiripan di bawah 70% |
| TC-18 | Foto gelap | Lulus | Tetap dianalisis dan muncul peringatan keyakinan 76%. Jenisnya salah, lihat bagian 5 |
| TC-19 | Model gagal dimuat | Lulus | Diuji dengan APK yang berkas `.tflite`-nya dibuang. Analisis menampilkan "Analisis gagal", rekomendasi item lama tetap muncul dari aturan harmoni (skor 82). Setelah itu APK asli dipasang lagi |
| TC-20 | Rekomendasi muncul | Lulus | Kartu outfit tampil dengan skor |
| TC-21 | Alasan tampil | Lulus | Alasan warna, formalitas, dan skor tampil. Isi alasan bisa salah karena BUG-06 |
| TC-22 | Simpan outfit | Lulus | Muncul "Outfit disimpan." dan tombol berubah menjadi Tersimpan |
| TC-23 | Outfit tersimpan | Lulus | Tetap ada setelah aplikasi ditutup paksa |
| TC-24 | Riwayat rekomendasi | Lulus | Outfit yang dibuka tercatat, dan tetap ada setelah aplikasi ditutup paksa |
| TC-25 | Tab Detail | Lulus | Warna, Styling, dan Lemari terisi |
| TC-26 | Profil sesuai Google | Lulus | Dengan dua akun: nama, email, inisial, dan foto Profil sesuai masing-masing akun |
| TC-27 | Ubah preferensi | Gagal | Nama dan pengaturan notifikasi tersimpan setelah aplikasi dibuka ulang, tetapi layar menjadi merah setiap dialog Edit Profil ditutup (BUG-04) |
| TC-28 | Admin master data | Belum | Halaman Admin belum dibuat. Tugas ini (E8.6, Izza) masih berstatus Belum, dan PR #36 ditutup tanpa digabung ke dev. Di build yang diuji tidak ada rute admin; menu Admin Panel hanya menampilkan "Admin Panel belum tersedia di versi ini". Diuji setelah halaman Admin masuk ke dev |
| TC-29 | Admin tanpa hak | Belum | Sama dengan TC-28: rute admin belum ada, jadi belum ada halaman yang bisa dicoba dibuka oleh pengguna biasa. Menu Admin Panel sudah tampil untuk semua pengguna (BUG-03). Diuji setelah halaman Admin masuk ke dev |
| TC-30 | Latensi inferensi | Lulus | 5 foto, semuanya di bawah 2 detik (target 3 detik), sudah termasuk jeda pengambilan layar sekitar 0,5 detik. Diukur dengan build debug |
| TC-31 | Ukuran model | Lulus | `yolo11n_cls.tflite` 6,18 MB |
| TC-32 | Kompatibilitas 3 perangkat | Belum | Rencana uji meminta 3 perangkat. Baru 1 ponsel yang dipakai (Samsung Galaxy A26). Perlu 2 ponsel lain, sebaiknya dengan versi Android dan ukuran layar berbeda |
| TC-33 | Orientasi layar | Lulus | Home dan Detail tanpa overflow di posisi mendatar |
| TC-34 | Penyimpanan penuh | Belum | Baru sebagian. Memori ponsel diisi sampai tersisa 182 MB: analisis dan simpan tetap berjalan tanpa crash. Hasil yang diharapkan adalah pesan error saat memori benar-benar penuh, dan itu belum diuji karena mengisi memori ponsel pribadi sampai habis berisiko mengganggu aplikasi lain. Sebaiknya diuji di ponsel khusus uji |

Kasus tambahan di luar rencana:

| ID | Skenario | Status | Catatan |
|---|---|---|---|
| TX-01 | Onboarding 3 slide dan tombol Lanjut | Lulus | Slide 1 sampai 3 tampil utuh, slide terakhir menampilkan tombol Masuk |
| TX-02 | Tombol Lewati di onboarding | Lulus | Langsung ke Login |
| TX-03 | Layar Buat Akun | Lulus | Menjelaskan pendaftaran email belum tersedia |
| TX-04 | Rute privat tanpa login | Lulus | Dicek di kode dan lewat TC-05 |
| TX-05 | Deteksi dan simpan tanpa internet | Lulus | Wi-Fi dan data dimatikan, item tetap tersimpan |
| TX-06 | Edit nama outfit tersimpan | Gagal | Nama tersimpan, tetapi layar menjadi merah (BUG-04) |
| TX-07 | Data lama sebelum klaim akun | Belum | Butuh data lemari yang dibuat sebelum login (dari versi lama). Ponsel yang dipakai tidak punya data lama itu |

## 4. Daftar bug

| ID | Ringkasan | Tingkat |
|---|---|---|
| BUG-01 | Tidak ada pesan saat login tanpa internet | Sedang |
| BUG-02 | Onboarding tampil setiap kali aplikasi dibuka | Tinggi |
| BUG-03 | Menu Admin Panel tampil untuk semua pengguna | Rendah |
| BUG-04 | Layar merah setelah dialog edit ditutup | Tinggi |
| BUG-05 | Izin kamera langsung diminta lagi setelah ditolak | Sedang |
| BUG-06 | Warna pakaian terbaca dari latar belakang | Sedang |
| BUG-07 | Karakter rusak di kartu lemari | Rendah |
| BUG-08 | Mode tanpa akun tidak bisa menyimpan pakaian | Rendah |
| BUG-09 | Pesan lemari kosong menyebut tombol yang tidak ada | Rendah |
| BUG-10 | Nilai dan panah menu Profil tidak rata kanan | Rendah |
| BUG-11 | Hapus akun ditolak Firestore | Tinggi |

Perangkat untuk semua bug: Samsung Galaxy A26, Android 17. Semua bug masih ada
pada build yang diuji.

```
ID: BUG-01
Kasus uji: TC-03
Langkah reproduksi:
1. Matikan Wi-Fi dan data seluler.
2. Di Login, tekan Masuk dengan Google.
3. Tunggu atau tutup layar Google.
Hasil aktual: Kembali ke Login tanpa pesan apa pun.
Hasil diharapkan: Muncul pesan "Tidak ada koneksi internet." di Login.
Tingkat: sedang
Penyebab dugaan: kegagalan jaringan dilaporkan Google sebagai pembatalan, lalu
  diabaikan (lib/services/auth_service.dart:72,
  lib/screens/auth/login_screen.dart:84). Saran: cek koneksi sebelum membuka
  Google Sign-In.
Bukti: bukti-uji-fungsional/bug-01-login-tanpa-internet.png
```

```
ID: BUG-02
Kasus uji: TC-04
Langkah reproduksi:
1. Login dengan Google sampai masuk Home.
2. Tutup paksa aplikasi, lalu buka lagi.
Hasil aktual: Onboarding tampil lagi setiap kali aplikasi dibuka. Setelah
  Lewati ditekan, aplikasi langsung masuk ke Home tanpa login ulang.
Hasil diharapkan: Onboarding hanya tampil sekali; pengguna yang masih login
  langsung masuk ke Home.
Tingkat: tinggi
Penyebab dugaan: splash selalu menuju onboarding
  (lib/screens/splash/splash_screen.dart:27).
Bukti: bukti-uji-fungsional/bug-02-onboarding-sudah-login.png
```

```
ID: BUG-03
Kasus uji: TC-28, TC-29
Langkah reproduksi:
1. Login dengan akun biasa, buka Profil, lihat grup ACCOUNT.
Hasil aktual: Menu Admin Panel dengan lencana ADMIN tampil untuk semua pengguna
  dan hanya memunculkan "Admin Panel belum tersedia di versi ini." Label menu
  masih campur bahasa Inggris.
Hasil diharapkan: Menu hanya tampil untuk admin, atau disembunyikan sampai
  halamannya ada.
Tingkat: rendah
Lokasi: lib/screens/profile/profile_screen.dart:344
Bukti: bukti-uji-fungsional/bug-03-10-menu-profil.png
```

```
ID: BUG-04
Kasus uji: TC-27, TX-06
Langkah reproduksi (Profil):
1. Buka Profil, tekan Edit Profile. Kolom nama langsung aktif.
2. Tekan Batal atau Simpan.
Langkah reproduksi (Outfit):
1. Lemari, Outfit Tersimpan, tekan lama satu outfit, pilih Edit.
2. Ketuk kolom nama, ubah isinya, tekan Simpan.
Hasil aktual: Seluruh layar menjadi merah dengan pesan "_dependents.isEmpty is
  not true". Aplikasi harus ditutup paksa. Perubahan nama tetap tersimpan.
Hasil diharapkan: Dialog tertutup dan kembali ke layar sebelumnya.
Tingkat: tinggi
Catatan: terjadi setiap kali dialog Edit Profil ditutup. Di Edit outfit terjadi
  bila kolom nama aktif. Layar merah berasal dari pemeriksaan build debug;
  dampaknya di build rilis belum diuji.
Penyebab dugaan: controller.dispose() dipanggil tepat setelah showDialog
  selesai, saat animasi tutup dialog masih memakai kolom teksnya
  (lib/screens/profile/profile_screen.dart:97,
  lib/services/saved_outfit_actions.dart:149).
Bukti: bukti-uji-fungsional/bug-04-edit-profil.png,
  bukti-uji-fungsional/bug-04-edit-outfit.png
```

```
ID: BUG-05
Kasus uji: TC-14
Langkah reproduksi:
1. Cabut izin kamera Sera-Z di Pengaturan.
2. Buka Sera-Z, tekan Foto Pakaian.
3. Pilih Jangan izinkan.
Hasil aktual: Dialog izin yang sama langsung muncul lagi. Setelah ditolak kedua
  kali, Android menandai izin sebagai ditolak permanen.
Hasil diharapkan: Setelah satu kali ditolak, tampil pesan dan tombol Buka
  Pengaturan; izin hanya diminta lagi bila pengguna menekan Muat Ulang.
Tingkat: sedang
Penyebab dugaan: menutup dialog izin memicu status resumed, dan aplikasi
  menyalakan ulang kamera (lib/screens/scan/camera_screen.dart:72).
Bukti: bukti-uji-fungsional/bug-05-izin-kamera.png
```

```
ID: BUG-06
Kasus uji: TC-09, TC-21
Langkah reproduksi:
1. Pilih foto celana jeans biru tua berlatar putih, simpan ke lemari.
2. Buka rekomendasi yang memakai celana itu.
Hasil aktual: Celana tercatat berwarna Putih. Outfit diberi nama "Putih +
  Putih" dengan alasan "Seri netral tanpa warna".
Hasil diharapkan: Warna tercatat Navy atau Biru.
Tingkat: sedang, karena warna ikut menentukan skor dan alasan rekomendasi.
Catatan: pengguna bisa mengoreksi warna di halaman hasil deteksi. Ini bukan
  hasil model ML; warna dihitung dari piksel.
Penyebab dugaan: seluruh area tengah foto dihitung, jadi latar ikut terhitung
  pada pakaian yang ramping (lib/services/color_extractor.dart).
Bukti: bukti-uji-fungsional/bug-06-07-warna-celana.png
```

```
ID: BUG-07
Kasus uji: TC-09
Langkah reproduksi:
1. Buka Lemari yang berisi pakaian.
Hasil aktual: Pemisah jenis dan warna di kartu tampil sebagai "Â·".
Hasil diharapkan: Tampil sebagai "·".
Tingkat: rendah
Penyebab: teks salah encoding di
  lib/widgets/wardrobe/clothing_grid_card.dart:88.
Bukti: bukti-uji-fungsional/bug-06-07-warna-celana.png
```

```
ID: BUG-08
Kasus uji: TC-08 (mode tanpa akun)
Langkah reproduksi:
1. Logout, lalu di Login tekan Masuk tanpa akun.
2. Pindai pakaian, tekan Simpan ke Lemari.
Hasil aktual: "Gagal menyimpan ke lemari. Coba lagi." Selain itu halaman Login
  menyebut "Login Google tidak aktif di build ini" padahal aktif.
Hasil diharapkan: Pakaian tersimpan untuk pengguna Mode Uji, dan teks sesuai
  kondisi build.
Tingkat: rendah, hanya memengaruhi build debug untuk pengujian.
Penyebab dugaan: status login kosong dari Firebase menimpa pengguna Mode Uji
  (lib/services/providers.dart:54).
Bukti: bukti-uji-fungsional/bug-08-mode-tanpa-akun.png
```

```
ID: BUG-09
Kasus uji: TC-13
Langkah reproduksi:
1. Buka Lemari yang kosong.
Hasil aktual: Pesan berbunyi "Tekan tombol + untuk memotret", tetapi tombolnya
  berupa ikon kamera.
Hasil diharapkan: Pesan menyebut tombol kamera.
Tingkat: rendah
Lokasi: lib/screens/wardrobe/wardrobe_screen.dart:433
Bukti: bukti-uji-fungsional/bug-09-lemari-kosong.png
```

```
ID: BUG-10
Kasus uji: TC-27
Langkah reproduksi:
1. Buka Profil, lihat Outfit Tersimpan, Appearance, dan About Sera-Z.
Hasil aktual: Nilai dan panah berada di tengah baris, tidak sejajar dengan baris
  lain. Teks "Outfit Tersimpan" terpecah menjadi dua baris.
Hasil diharapkan: Nilai dan panah rata kanan.
Tingkat: rendah
Lokasi: lib/widgets/profile/profile_menu_group.dart:101
Bukti: bukti-uji-fungsional/bug-03-10-menu-profil.png
```

```
ID: BUG-11
Kasus uji: TC-06
Langkah reproduksi:
1. Login dengan akun Google kedua, buka Profil.
2. Tekan Hapus Akun, lalu Hapus.
Hasil aktual: Muncul "Gagal menghapus akun. Coba lagi." dan pengguna tetap di
  Profil. Log: "[cloud_firestore/permission-denied] PERMISSION_DENIED: Missing
  or insufficient permissions."
Hasil diharapkan: Profil Firestore, akun Firebase, dan data lemari terhapus,
  lalu kembali ke Login.
Tingkat: tinggi (TC-06 berprioritas tinggi)
Catatan: tidak ada data yang terhapus sebagian, karena akun Firebase baru
  dihapus setelah profil Firestore berhasil dihapus.
Penyebab dugaan: aturan Firestore di Firebase Console tidak mengizinkan
  pengguna menghapus dokumen profilnya (lib/services/auth_service.dart:134).
  Aturan Firestore tidak disimpan di repo.
```

## 5. Keterbatasan model ML

Temuan ini berasal dari model deteksi atau datanya, bukan dari alur aplikasi.
Jumlah fotonya sedikit, jadi ini contoh kasus dan bukan ukuran akurasi.

| Foto | Hasil model | Seharusnya |
|---|---|---|
| Meja | Atasan, 100% | Bukan pakaian (TC-17 gagal) |
| Atasan biru bertali, latar putih | 28%, ditolak sebagai bukan pakaian | Atasan |
| Sepatu | 62%, ditolak sebagai bukan pakaian | Sepatu |
| Rok merah | Terusan, 75% | Bawahan |
| Rok merah yang digelapkan | Aksesori, 76% | Bawahan |
| Kaos bergambar | Atasan, 100%, formalitas Formal | Atasan, Non formal |

- Model tidak punya kelas "bukan pakaian", sehingga ambang 70% tidak menahan
  foto meja.
- Pakaian yang ditolak tidak bisa dimasukkan dengan cara lain karena tidak ada
  pilihan isi jenis secara manual di layar "Pakaian tidak terdeteksi".

Bukti: `bukti-uji-fungsional/tc-17-18-model.png` dan
`bukti-uji-fungsional/tc-17-tidak-terdeteksi.png`.

Bukti kasus lain: `tc-19-tanpa-model.png` (TC-19), `tc-22-25-outfit.png`
(TC-22 sampai TC-25), `tc-33-lanskap.png` (TC-33), dan
`tx-01-03-onboarding-buat-akun.png` (TX-01 sampai TX-03).

## 6. Langkah berikut

1. Jalankan TC-32 di dua ponsel lain.
2. Jalankan TC-28 dan TC-29 setelah halaman Admin masuk ke dev.
3. Jalankan TX-07 dan sisa TC-34 di ponsel khusus uji.
4. Uji ulang TC-06 setelah aturan Firestore diperbaiki.
5. Uji ulang setiap bug setelah diperbaiki, lalu tambahkan kolom status di
   bagian 4. Untuk BUG-04, cek juga di build rilis.

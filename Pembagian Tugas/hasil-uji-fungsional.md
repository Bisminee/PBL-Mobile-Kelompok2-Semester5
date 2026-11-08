# Hasil Uji Fungsional Black-Box (E9.2)

Versi: 0.1 (sebagian)
Tanggal: 9 November 2026
Penguji: Ahmad Falahi
Acuan: `Pembagian Tugas/qa-plan.md` versi 1.0

## 1. Lingkungan

| Item | Keterangan |
|---|---|
| Build | APK debug dari `dev` commit `86552df` (PR #21) |
| Perangkat | Emulator `sdk_gphone16k_x86_64`, Android 17 (API 37), 720 x 1280 |
| Akun Google | Belum ada di emulator |
| Firebase | `google-services.json` proyek `sera-z`; SHA-1 debug laptop penguji belum terdaftar |
| Test otomatis | `flutter analyze` bersih, `flutter test` 72 test lulus |

Perangkat fisik belum dipakai. Kasus yang membutuhkan kamera fisik, dua akun,
atau beberapa versi Android ditandai belum dieksekusi.

## 2. Status eksekusi

Keterangan status:

- **Lulus**: hasil sesuai harapan.
- **Gagal**: hasil berbeda dari harapan; ada bug tercatat.
- **Terblokir**: tidak dapat dijalankan karena prasyarat belum terpenuhi.
- **Belum**: belum dijalankan (butuh perangkat fisik atau tahap lain).

| ID | Skenario | Status | Catatan |
|---|---|---|---|
| TC-01 | Login Google berhasil | Terblokir | Emulator tanpa akun Google; SHA-1 debug belum terdaftar |
| TC-02 | Login dibatalkan | Lulus | Dialog Google ditutup dengan tombol kembali; aplikasi tetap di Login tanpa error |
| TC-03 | Tanpa internet saat login | Gagal | BUG-02 |
| TC-04 | Sesi bertahan | Terblokir | Butuh login. Dari kode diduga gagal, lihat BUG-03 |
| TC-05 | Logout | Terblokir | Butuh login |
| TC-06 | Hapus akun | Terblokir | Butuh login |
| TC-07 | Hapus akun dibatalkan | Terblokir | Butuh login |
| TC-08 | Tambah item manual | Terblokir | Butuh login |
| TC-09 | Thumbnail tampil | Terblokir | Butuh login |
| TC-10 | Filter kategori | Terblokir | Butuh login |
| TC-11 | Hapus item | Terblokir | Butuh login |
| TC-12 | Data bertahan | Terblokir | Butuh login |
| TC-13 | Lemari kosong | Terblokir | Butuh login |
| TC-14 | Izin kamera ditolak | Terblokir | Butuh login |
| TC-15 | Ambil foto | Belum | Butuh login; kamera emulator hanya scene virtual |
| TC-16 | Ganti kamera | Belum | Butuh login dan perangkat fisik |
| TC-17 | Objek bukan pakaian | Terblokir | Butuh login |
| TC-18 | Foto gelap | Belum | Butuh perangkat fisik |
| TC-19 | Model gagal dimuat | Terblokir | Butuh login dan build tanpa aset model |
| TC-20 | Rekomendasi muncul | Terblokir | Butuh login |
| TC-21 | Alasan tampil | Terblokir | Butuh login |
| TC-22 | Simpan outfit | Terblokir | Butuh login |
| TC-23 | Outfit tersimpan | Terblokir | Butuh login |
| TC-24 | Riwayat rekomendasi | Terblokir | Butuh login |
| TC-25 | Tab Detail | Terblokir | Butuh login; widget test tab Detail lulus |
| TC-26 | Profil sesuai Google | Belum | Butuh dua akun Google |
| TC-27 | Ubah preferensi | Terblokir | Butuh login |
| TC-28 | Admin master data | Terblokir | Butuh login; rute admin belum ada di `app_router.dart` |
| TC-29 | Admin tanpa hak | Terblokir | Rute admin belum ada di `app_router.dart` |
| TC-30 | Latensi inferensi | Belum | Diukur di perangkat fisik (E7.6) |
| TC-31 | Ukuran model | Lulus | `yolo11n_cls.tflite` 6,26 MB, di bawah 20 MB. APK debug 212 MB tidak mewakili rilis |
| TC-32 | Kompatibilitas 3 perangkat | Belum | Baru 1 emulator |
| TC-33 | Orientasi layar | Terblokir | Butuh login untuk Home dan Detail |
| TC-34 | Penyimpanan penuh | Belum | Prioritas rendah |

Kasus tambahan di luar rencana:

| ID | Skenario | Status | Catatan |
|---|---|---|---|
| TX-01 | Onboarding 3 slide dan tombol Lanjut | Lulus | Penomoran 01-03 dan tombol berubah menjadi Masuk di slide 3 |
| TX-02 | Tombol Lewati di onboarding | Lulus | Langsung ke Login |
| TX-03 | Layar Buat Akun | Lulus | Menjelaskan pendaftaran email belum tersedia; tombol Kembali ke Login ada |
| TX-04 | Rute privat tanpa login | Lulus | `redirect` mengarahkan ke Login (dicek di kode) |

Ringkasan: 34 kasus rencana, 2 lulus, 1 gagal, 24 terblokir, 7 belum.

## 3. Daftar bug

```
ID: BUG-01
Kasus uji: TX-01
Perangkat: Emulator Android 17, 720 x 1280
Langkah reproduksi:
1. Buka aplikasi dengan data kosong.
2. Tunggu splash selesai sampai slide onboarding 1 tampil.
Hasil aktual: Judul "Kenali Pakaianmu" tepat di atas tombol Lanjut; teks
  deskripsi di bawahnya tidak terlihat. Deskripsi baru tampak bila slide digulir,
  tetapi tidak ada petunjuk bahwa slide bisa digulir.
Hasil diharapkan: Judul dan deskripsi terlihat tanpa menggulir.
Tingkat: rendah
Penyebab dugaan: ilustrasi berukuran tetap 380 px di
  lib/screens/onboarding/onboarding_screen.dart:144.
Bukti: bukti-uji-fungsional/bug-01-onboarding-deskripsi.png
```

```
ID: BUG-02
Kasus uji: TC-03
Perangkat: Emulator Android 17, tanpa akun Google
Langkah reproduksi:
1. Matikan Wi-Fi dan data seluler.
2. Buka aplikasi, tekan Lewati, lalu tekan Masuk dengan Google.
3. Layar Google menampilkan "Something went wrong ... You don't have a network
   connection". Tekan kembali.
Hasil aktual: Aplikasi kembali ke Login tanpa pesan apa pun. Pesan koneksi hanya
  dari layar Google berbahasa Inggris.
Hasil diharapkan: Aplikasi menampilkan "Tidak ada koneksi internet." di layar
  Login.
Tingkat: sedang
Penyebab dugaan: kegagalan alur akun Google dibaca sebagai
  GoogleSignInExceptionCode.canceled sehingga dilempar AuthCancelledException
  dan diabaikan (lib/services/auth_service.dart:63,
  lib/screens/auth/login_screen.dart:59). Saran: cek konektivitas sebelum
  memanggil Google Sign-In.
Catatan: perilaku pada perangkat yang sudah punya akun Google perlu diuji ulang.
Bukti: bukti-uji-fungsional/bug-02-offline-google.png,
  bukti-uji-fungsional/bug-02-offline-kembali.png
```

```
ID: BUG-03
Kasus uji: TC-04 (dugaan), TX-01
Perangkat: Emulator Android 17
Langkah reproduksi:
1. Buka aplikasi, lewati onboarding.
2. Tutup paksa aplikasi, buka lagi.
Hasil aktual: Onboarding tampil lagi setiap kali aplikasi dibuka. Splash
  selalu menuju onboarding (lib/screens/splash/splash_screen.dart:27), dan
  redirect tidak memindahkan pengguna yang sudah login dari splash/onboarding
  (lib/config/app_router.dart:39-47). Pengguna yang sudah login diduga harus
  melewati onboarding dan menekan Masuk setiap kali membuka aplikasi.
Hasil diharapkan: Onboarding hanya tampil pada pembukaan pertama; pengguna yang
  sesinya masih aktif langsung masuk ke Home (TC-04).
Tingkat: tinggi (menggagalkan TC-04 berprioritas tinggi)
Status: onboarding berulang terkonfirmasi di emulator; bagian pengguna yang
  sudah login perlu dikonfirmasi setelah login dapat dilakukan.
Bukti: bukti-uji-fungsional/bug-03-onboarding-ulang.png
```

```
ID: BUG-04
Kasus uji: TC-28, TC-29
Perangkat: tinjauan kode (belum dijalankan karena butuh login)
Langkah reproduksi:
1. Login, buka Profil.
2. Lihat grup ACCOUNT.
Hasil aktual: Menu "Admin Panel" (lencana ADMIN) dan "Change Password" dibuat
  tanpa onTap (lib/screens/profile/profile_screen.dart:173-185), sehingga tidak
  melakukan apa pun. Admin Panel tampil untuk semua pengguna, dan Change
  Password tidak relevan karena login hanya lewat Google. Label menu masih
  berbahasa Inggris.
Hasil diharapkan: Admin Panel membuka halaman master data dan hanya tampil
  untuk admin; menu Change Password dihapus atau disembunyikan; label dalam
  Bahasa Indonesia.
Tingkat: sedang
Status: dari kode; perlu konfirmasi setelah login. Halaman Admin (E8.6) mungkin
  masih di branch feat/admin-master-data yang belum digabung.
```

## 4. Penghambat dan langkah berikut

1. **SHA-1 debug laptop penguji belum terdaftar di Firebase.** Tanpa itu login
   Google gagal walaupun emulator punya akun. Daftarkan SHA-1 lewat
   `cd android; ./gradlew signingReport`, unduh ulang `google-services.json`.
2. **Emulator perlu akun Google uji.** Penguji menambahkan akun sendiri lewat
   Settings, Passwords and accounts.
3. Setelah dua hal di atas, lanjutkan TC-01, TC-04 sampai TC-29, dan TC-33.
4. TC-15, TC-16, TC-18, TC-26, TC-30, dan TC-32 dijalankan di perangkat fisik
   pada uji perangkat (Bisma, 8 November) atau minggu berikutnya.
5. BUG-03 sebaiknya diperbaiki sebelum uji perangkat karena memengaruhi TC-04.

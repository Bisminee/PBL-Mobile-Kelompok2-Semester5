"""Membuat workbook TS/TC Sera-Z.

Jalankan dengan Python yang memiliki openpyxl:
    python tools/generate_ts_tc_xlsx.py
"""
from openpyxl import Workbook
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.formatting.rule import FormulaRule
from openpyxl.worksheet.datavalidation import DataValidation


OUT = "TC-TS-Sera-Z.xlsx"

NAVY = "1F4E79"
BLUE = "D9E2F3"
GREEN = "C6EFCE"
YELLOW = "FFEB9C"
RED = "FFC7CE"
GRAY = "D9D9D9"
WHITE = "FFFFFF"

THIN = Side(style="thin", color="B7B7B7")
BORDER = Border(left=THIN, right=THIN, top=THIN, bottom=THIN)

STATUS_TC = ["Belum dijalankan", "Lulus", "Gagal", "Belum", "Tidak berlaku"]
STATUS_TS = ["Belum", "Sebagian", "Lulus", "Tidak berlaku"]


def tc(ts, modul, judul, prioritas, jenis, otomasi, prasyarat, langkah,
       data, expected, status="Belum dijalankan", actual="", bukti="", catatan=""):
    return {
        "ts": ts, "modul": modul, "judul": judul, "prioritas": prioritas,
        "jenis": jenis, "otomasi": otomasi, "prasyarat": prasyarat,
        "langkah": langkah, "data": data, "expected": expected,
        "status": status, "actual": actual, "bukti": bukti, "catatan": catatan,
    }


tcs = []
# TS-01 Autentikasi
tcs.append(tc("TS-01", "Autentikasi", "Login Google berhasil", "P0", "Fungsional", "Manual",
    "APK 2019 terpasang; akun Google uji tersedia; internet aktif.",
    "1. Buka aplikasi.\n2. Tekan Masuk dengan Google.\n3. Pilih akun uji.\n4. Tunggu sampai Home tampil.",
    "Akun Google uji", "Masuk ke Home; nama akun tampil di Profil.",
    catatan="Status lama: Lulus di build 0c49028. Wajib dijalankan ulang di APK 2019."))
tcs.append(tc("TS-01", "Autentikasi", "Login Google dibatalkan", "P1", "Fungsional", "Manual",
    "APK 2019; internet aktif.",
    "1. Tekan Masuk dengan Google.\n2. Tutup layar pemilihan akun.",
    "Akun Google uji", "Tetap di Login; tidak ada crash; tidak masuk Home."))
tcs.append(tc("TS-01", "Autentikasi", "Login tanpa internet", "P0", "Error Handling", "Manual",
    "APK 2019; Wi-Fi dan data seluler dimatikan.",
    "1. Matikan Wi-Fi dan data.\n2. Tekan Masuk dengan Google.\n3. Tunggu atau tutup layar Google.",
    "Tanpa jaringan", "Muncul pesan tidak ada koneksi; tetap di Login.",
    catatan="Status lama: Gagal BUG-01. Sudah ada PR #82; belum diverifikasi ulang di APK 2019."))
tcs.append(tc("TS-01", "Autentikasi", "Sesi bertahan setelah restart", "P0", "Fungsional", "Manual",
    "Sudah login; APK 2019.",
    "1. Tutup paksa aplikasi.\n2. Buka lagi.\n3. Tunggu startup.",
    "Akun uji", "Langsung ke Home; tidak kembali ke Login/onboarding.",
    catatan="Status lama: Gagal BUG-02 karena onboarding muncul lagi. PR #80 perlu diverifikasi."))
tcs.append(tc("TS-01", "Autentikasi", "Logout", "P0", "Fungsional", "Manual",
    "Sudah login.",
    "1. Buka Profil.\n2. Tekan Logout.\n3. Setelah itu tekan tombol kembali.",
    "Akun uji", "Kembali ke Login; rute privat tidak bisa dibuka dengan tombol kembali."))
tcs.append(tc("TS-01", "Autentikasi", "Rute privat tanpa login", "P1", "Keamanan", "Manual",
    "Belum login.",
    "1. Coba buka Home, Lemari, Outfit, dan Profil lewat deep link/riwayat navigasi.",
    "Tanpa sesi", "Dialihkan ke Login; tidak ada data privat yang tampil."))
tcs.append(tc("TS-01", "Autentikasi", "Ganti akun Google", "P1", "Fungsional", "Manual",
    "Dua akun uji; sudah login dengan akun pertama.",
    "1. Logout.\n2. Login dengan akun kedua.\n3. Buka Profil dan Lemari.",
    "Akun A dan B", "Data akun A tidak terlihat pada akun B; profil B tampil."))
tcs.append(tc("TS-01", "Autentikasi", "Mode Uji tanpa akun", "P2", "Fungsional", "Manual",
    "Firebase tidak tersedia atau tombol Mode Uji tampil.",
    "1. Tekan Masuk tanpa akun.\n2. Buka Lemari.\n3. Coba simpan satu item.",
    "Mode Uji", "Masuk ke Home; data mode uji terpisah; simpan tidak crash."))

# TS-02 Onboarding dan startup
tcs.append(tc("TS-02", "Onboarding", "Onboarding tiga slide", "P1", "Fungsional", "Manual",
    "Aplikasi baru dipasang atau data onboarding dihapus.",
    "1. Buka aplikasi.\n2. Baca slide 1 sampai 3.\n3. Tekan Lanjut.",
    "Pemasangan baru", "Tiga slide tampil; slide terakhir punya tombol Masuk."))
tcs.append(tc("TS-02", "Onboarding", "Tombol Lewati", "P1", "Fungsional", "Manual",
    "Onboarding tampil.",
    "1. Tekan Lewati.",
    "Pemasangan baru", "Langsung ke Login tanpa error."))
tcs.append(tc("TS-02", "Onboarding", "Onboarding hanya sekali", "P0", "Fungsional", "Manual",
    "Sudah pernah menyelesaikan onboarding dan login.",
    "1. Tutup paksa aplikasi.\n2. Buka lagi.\n3. Perhatikan layar pertama.",
    "Akun uji", "Onboarding tidak muncul lagi; langsung ke Home/Login sesuai sesi.",
    catatan="Status lama: Gagal BUG-02. PR #80 sudah ada; verifikasi ulang."))
tcs.append(tc("TS-02", "Startup", "Splash ke Home saat sesi aktif", "P0", "Fungsional", "Manual",
    "Sesi Google aktif.",
    "1. Tutup paksa aplikasi.\n2. Buka aplikasi.\n3. Tunggu splash selesai.",
    "Akun uji", "Splash selesai langsung ke Home."))
tcs.append(tc("TS-02", "Onboarding", "Onboarding setelah logout", "P2", "Fungsional", "Manual",
    "Pernah login lalu logout.",
    "1. Logout.\n2. Tutup dan buka aplikasi.\n3. Lihat layar awal.",
    "Akun uji", "Onboarding tidak mengulang; masuk ke Login."))

# TS-03 Scan dan klasifikasi
tcs.append(tc("TS-03", "Scan", "Ambil foto dengan kamera", "P0", "Fungsional", "Manual",
    "Izin kamera diberikan.",
    "1. Tekan tombol scan.\n2. Pilih kamera.\n3. Arahkan ke pakaian.\n4. Tekan tombol ambil.",
    "Satu pakaian dengan latar sederhana", "Pratinjau foto tampil; tombol gunakan foto tersedia.",
    catatan="Status lama: Lulus di build 0c49028."))
tcs.append(tc("TS-03", "Scan", "Ganti kamera depan/belakang", "P2", "Fungsional", "Manual",
    "Kamera terbuka.",
    "1. Tekan tombol ganti kamera.\n2. Amati pratinjau.\n3. Kembali ke kamera belakang.",
    "Satu objek", "Pratinjau berganti kamera tanpa crash."))
tcs.append(tc("TS-03", "Scan", "Galeri dan crop", "P0", "Fungsional", "Manual",
    "Ada foto pakaian di galeri.",
    "1. Pilih galeri.\n2. Pilih foto.\n3. Atur crop.\n4. Tekan gunakan.",
    "Foto pakaian", "Crop tersimpan; lanjut ke analyzing tanpa error.",
    catatan="Status lama: Lulus; uji ulang pada APK 2019."))
tcs.append(tc("TS-03", "Klasifikasi", "Deteksi dengan confidence minimal 0,70", "P0", "ML", "Manual",
    "Foto pakaian jelas.",
    "1. Scan foto.\n2. Tunggu analyzing.\n3. Catat label dan confidence.",
    "Foto kaos atau celana yang jelas", "Hasil deteksi tampil; confidence >= 0,70; jenis dapat dikoreksi."))
tcs.append(tc("TS-03", "Klasifikasi", "Deteksi di bawah 0,70", "P0", "ML", "Manual",
    "Foto buram, gelap, atau bukan pakaian.",
    "1. Scan foto.\n2. Tunggu analyzing.\n3. Amati hasil.",
    "Foto sulit", "Layar Pakaian tidak terdeteksi muncul; tidak ada klaim jenis."))
tcs.append(tc("TS-03", "Klasifikasi", "Foto gelap", "P1", "Fungsional", "Manual",
    "Foto dengan pencahayaan rendah.",
    "1. Scan foto gelap.\n2. Tunggu analyzing.\n3. Catat peringatan confidence.",
    "Foto gelap", "Tidak crash; hasil atau peringatan confidence tampil.",
    catatan="Status lama: Lulus dengan peringatan 76%; jenis bisa salah."))
tcs.append(tc("TS-03", "Klasifikasi", "Objek bukan pakaian", "P1", "ML", "Manual",
    "Foto meja/laptop/tangan.",
    "1. Scan objek bukan pakaian.\n2. Tunggu analyzing.",
    "Foto non-fashion", "Model tidak yakin atau menampilkan other; tidak menyimpan otomatis.",
    catatan="Status lama: Gagal karena keterbatasan model; cek threshold dan fallback."))
tcs.append(tc("TS-03", "Koreksi", "Koreksi jenis pakaian manual", "P1", "Fungsional", "Manual",
    "Sudah ada hasil deteksi.",
    "1. Tekan pilihan jenis lain.\n2. Pilih jenis yang benar.\n3. Simpan.",
    "Hasil deteksi", "Jenis berubah; formalitas dan style dihitung ulang."))
tcs.append(tc("TS-03", "Koreksi", "Koreksi warna manual", "P1", "Fungsional", "Manual",
    "Sudah ada hasil deteksi.",
    "1. Buka pilihan warna.\n2. Pilih warna berbeda.\n3. Amati hex dan komposisi.",
    "Hasil deteksi", "Warna dan hex berubah; komposisi gambar tetap tampil."))
tcs.append(tc("TS-03", "Scan", "Simpan hasil ke lemari", "P0", "Fungsional", "Manual",
    "Hasil deteksi sudah benar.",
    "1. Tekan Simpan ke Lemari.\n2. Buka Lemari.\n3. Cari item baru.",
    "Satu item", "Item muncul di Lemari dengan foto, jenis, dan warna."))
tcs.append(tc("TS-03", "Preprocessing", "Foto portrait dengan EXIF", "P1", "Fungsional", "Manual",
    "Foto portrait dari kamera.",
    "1. Scan foto portrait.\n2. Amati preview dan hasil.\n3. Bandingkan dengan foto lanskap.",
    "Foto portrait", "Foto tidak miring; preprocessing EXIF bekerja."))
tcs.append(tc("TS-03", "Preprocessing", "Tensor NCHW 1x3x224x224", "P1", "Regresi", "Otomatis",
    "Test classifier tersedia.",
    "1. Jalankan test preprocessing.\n2. Periksa ukuran dan urutan tensor.",
    "Foto contoh", "Tensor berbentuk [1,3,224,224], nilai 0..1, urutan R-G-B per bidang."))

# TS-04 Lemari
tcs.append(tc("TS-04", "Lemari", "Tambah item lewat scan", "P0", "Fungsional", "Manual",
    "Sudah login; scan berhasil.",
    "1. Simpan hasil scan.\n2. Buka tab Lemari.\n3. Cari item.",
    "Satu pakaian", "Item tampil; jumlah lemari bertambah."))
tcs.append(tc("TS-04", "Lemari", "Thumbnail tampil", "P1", "Fungsional", "Manual",
    "Lemari berisi item.",
    "1. Buka Home dan Lemari.\n2. Amati thumbnail.",
    "Minimal satu item", "Thumbnail tampil; tidak ada gambar rusak."))
tcs.append(tc("TS-04", "Lemari", "Filter kategori", "P1", "Fungsional", "Manual",
    "Lemari berisi atasan, bawahan, dan sepatu.",
    "1. Pilih filter Atasan.\n2. Pilih Bawahan.\n3. Pilih Sepatu.",
    "Tiga kategori", "Daftar berubah sesuai filter; filter kosong menampilkan pesan."))
tcs.append(tc("TS-04", "Lemari", "Detail item", "P1", "Fungsional", "Manual",
    "Lemari berisi item.",
    "1. Tekan item.\n2. Amati tab Warna, Styling, dan Lemari.",
    "Satu item", "Data item tampil lengkap; tab dapat dibuka."))
tcs.append(tc("TS-04", "Lemari", "Edit atribut pakaian", "P0", "Fungsional", "Manual",
    "Lemari berisi item.",
    "1. Buka detail item.\n2. Tekan pensil.\n3. Ubah jenis, warna, formalitas, style.\n4. Simpan.",
    "Satu item", "Perubahan tersimpan; foto tidak berubah; data tampil di detail."))
tcs.append(tc("TS-04", "Lemari", "Hapus item", "P0", "Fungsional", "Manual",
    "Lemari berisi item.",
    "1. Tekan lama item.\n2. Pilih Hapus.\n3. Konfirmasi.",
    "Satu item", "Item hilang; outfit terkait tidak crash."))
tcs.append(tc("TS-04", "Lemari", "Data bertahan setelah restart", "P1", "Fungsional", "Manual",
    "Lemari berisi item.",
    "1. Tutup paksa aplikasi.\n2. Buka lagi.\n3. Buka Lemari.",
    "Minimal satu item", "Item tetap ada."))
tcs.append(tc("TS-04", "Lemari", "Lemari kosong", "P2", "Fungsional", "Manual",
    "Akun tanpa item.",
    "1. Buka Lemari.",
    "Akun kosong", "Pesan lemari kosong tampil; tombol tambah tersedia; teks sesuai tombol."))
tcs.append(tc("TS-04", "Data", "Scope data per akun", "P0", "Keamanan", "Manual",
    "Dua akun uji dengan item berbeda.",
    "1. Login akun A, catat item.\n2. Logout, login akun B.\n3. Buka Lemari.",
    "Akun A dan B", "Item A tidak terlihat di B; data B tetap terpisah."))
tcs.append(tc("TS-04", "Lemari", "Foto item hilang", "P2", "Error Handling", "Manual",
    "File foto item dihapus dari perangkat.",
    "1. Hapus file foto uji.\n2. Buka Lemari.",
    "Item dengan foto hilang", "Placeholder tampil; aplikasi tidak crash."))

# TS-05 Rekomendasi dan outfit
tcs.append(tc("TS-05", "Rekomendasi", "Rekomendasi muncul", "P0", "Fungsional", "Manual",
    "Lemari punya atasan dan bawahan.",
    "1. Buka rekomendasi.\n2. Amati kartu outfit.",
    "Minimal dua item", "Maksimal tiga outfit tampil dengan skor."))
tcs.append(tc("TS-05", "Rekomendasi", "Alasan outfit tampil", "P1", "Fungsional", "Manual",
    "Rekomendasi tampil.",
    "1. Buka detail/skor outfit.\n2. Baca alasan warna, formalitas, skor.",
    "Satu outfit", "Alasan tampil dan sesuai item; tidak ada teks kosong."))
tcs.append(tc("TS-05", "Outfit", "Simpan outfit", "P0", "Fungsional", "Manual",
    "Rekomendasi tampil.",
    "1. Tekan Simpan Outfit.\n2. Amati tombol dan snackbar.",
    "Satu outfit", "Muncul Outfit disimpan; tombol berubah menjadi Tersimpan."))
tcs.append(tc("TS-05", "Outfit", "Outfit tersimpan setelah restart", "P0", "Fungsional", "Manual",
    "Sudah menyimpan outfit.",
    "1. Tutup paksa aplikasi.\n2. Buka lagi.\n3. Buka Outfit Tersimpan.",
    "Satu outfit", "Outfit tetap ada; nama dan item sesuai."))
tcs.append(tc("TS-05", "Riwayat", "Riwayat rekomendasi", "P1", "Fungsional", "Manual",
    "Sudah membuka rekomendasi.",
    "1. Buka riwayat.\n2. Periksa item dan tanggal.\n3. Restart aplikasi.",
    "Satu riwayat", "Riwayat tercatat dan tetap ada setelah restart."))
tcs.append(tc("TS-05", "Outfit", "Detail outfit tersimpan", "P0", "Fungsional", "Manual",
    "Sudah menyimpan outfit.",
    "1. Buka Outfit Tersimpan.\n2. Tekan outfit.\n3. Buka tab Warna, Styling, Lemari.",
    "Satu outfit", "Detail lengkap; tab berfungsi; tidak ada panduan Cara membaca."))
tcs.append(tc("TS-05", "Outfit", "Edit nama outfit", "P1", "Fungsional", "Manual",
    "Sudah menyimpan outfit.",
    "1. Tekan lama outfit.\n2. Pilih Edit.\n3. Ubah nama.\n4. Simpan.",
    "Satu outfit", "Nama berubah; dialog tertutup tanpa layar merah.",
    catatan="Status lama: Gagal BUG-04 karena layar merah. PR #81 sudah ada; verifikasi ulang."))
tcs.append(tc("TS-05", "Outfit", "Menu tekan lama", "P1", "Fungsional", "Manual",
    "Sudah menyimpan outfit.",
    "1. Tekan lama kartu outfit.\n2. Amati menu.",
    "Satu outfit", "Menu Lihat, Edit, dan Hapus tampil."))
tcs.append(tc("TS-05", "Outfit", "Hapus outfit", "P1", "Fungsional", "Manual",
    "Sudah menyimpan outfit.",
    "1. Tekan lama outfit.\n2. Pilih Hapus.\n3. Konfirmasi.",
    "Satu outfit", "Outfit hilang; item lemari tetap ada."))
tcs.append(tc("TS-05", "Rekomendasi", "Filter formalitas", "P1", "Fungsional", "Manual",
    "Lemari berisi item formal dan casual.",
    "1. Buka rekomendasi.\n2. Ubah filter formalitas.\n3. Amati hasil.",
    "Dua tingkat formalitas", "Rekomendasi berubah sesuai filter; tidak crash."))

# TS-06 Firebase dan preferensi
tcs.append(tc("TS-06", "Preferensi", "Simpan outfit memperbarui preferensi lokal", "P0", "Data", "Manual",
    "Sudah login; minimal satu outfit dapat disimpan.",
    "1. Simpan outfit.\n2. Buka preferensi lokal atau cek database.\n3. Amati preferred_colors/formality/style.",
    "Satu outfit", "Preferensi lokal terisi; source saved_outfits."))
tcs.append(tc("TS-06", "Firebase", "Startup online mengunggah preferensi", "P0", "Data", "Manual",
    "Online; akun punya outfit dan preferensi lokal.",
    "1. Buka aplikasi saat online.\n2. Tunggu startup sync.\n3. Cek profiles/{uid}.preferences di Console.",
    "Akun uji", "Dokumen preferences terisi; updated_at sesuai."))
tcs.append(tc("TS-06", "Preferensi", "Startup offline memakai data lokal", "P0", "Error Handling", "Manual",
    "Preferensi lokal ada; internet dimatikan.",
    "1. Matikan internet.\n2. Buka aplikasi.\n3. Amati notifikasi dan data.",
    "Tanpa jaringan", "Data lokal tetap tampil; notifikasi offline muncul; tidak crash."))
tcs.append(tc("TS-06", "Preferensi", "Cloud lebih baru dipilih", "P1", "Data", "Manual",
    "Preferensi lokal dan cloud punya updated_at berbeda.",
    "1. Siapkan cloud lebih baru.\n2. Buka aplikasi.\n3. Cek preferensi yang dipakai.",
    "Dua versi", "Versi cloud yang lebih baru dipakai; tidak menimpa data baru dengan data lama."))
tcs.append(tc("TS-06", "Preferensi", "Akun tanpa outfit", "P1", "Data", "Manual",
    "Akun tanpa outfit tersimpan.",
    "1. Login.\n2. Buka preferensi.\n3. Cek upload.",
    "Akun kosong", "Preferensi kosong; upload dilewati; bukan error."))
tcs.append(tc("TS-06", "Firebase", "Firestore permission-denied", "P1", "Error Handling", "Manual",
    "Rules menolak akses.",
    "1. Gunakan akun tanpa izin.\n2. Buka aplikasi.\n3. Coba simpan preferensi.",
    "Akun tanpa izin", "Aplikasi memakai data lokal; tidak crash; error tercatat."))
tcs.append(tc("TS-06", "Privasi", "Foto dan outfit tidak dikirim ke Firestore", "P1", "Keamanan", "Manual",
    "Simpan outfit; online.",
    "1. Simpan outfit.\n2. Periksa dokumen Firestore.\n3. Cari field foto/outfit.",
    "Satu outfit", "Hanya metadata preferensi; tidak ada foto, path, atau daftar outfit."))

# TS-07 Profil, admin, akun
tcs.append(tc("TS-07", "Profil", "Profil sesuai akun Google", "P1", "Fungsional", "Manual",
    "Login dengan akun uji.",
    "1. Buka Profil.\n2. Cocokkan nama, email, inisial, foto.",
    "Akun Google", "Data profil sesuai akun."))
tcs.append(tc("TS-07", "Profil", "Edit nama profil", "P1", "Fungsional", "Manual",
    "Sudah login.",
    "1. Buka Profil.\n2. Tekan Edit Profil.\n3. Ubah nama.\n4. Simpan.",
    "Nama baru", "Nama tersimpan; dialog tertutup tanpa layar merah.",
    catatan="Status lama: Gagal BUG-04. PR #81 sudah ada; verifikasi ulang."))
tcs.append(tc("TS-07", "Profil", "Dialog edit tidak layar merah", "P0", "Regresi", "Manual",
    "Sudah login.",
    "1. Buka Edit Profil.\n2. Tekan Batal.\n3. Ulangi dengan Simpan.",
    "Nama uji", "Dialog tertutup; tidak ada error _dependents.isEmpty.",
    catatan="Perbaikan PR #81; perlu bukti di APK 2019."))
tcs.append(tc("TS-07", "Admin", "Admin Panel tidak ada", "P0", "Regresi", "Manual",
    "Sudah login sebagai pengguna biasa.",
    "1. Buka Profil.\n2. Cari menu Admin Panel.",
    "Akun biasa", "Menu Admin Panel tidak ada.",
    status="Lulus", actual="Test profile_actions_test.dart memastikan Admin Panel tidak ada.",
    bukti="test/profile_actions_test.dart; raw/flutter-test.txt; PR #86",
    catatan="Screenshot profil terbaru belum tersedia karena perangkat terkunci saat pengambilan bukti."))
tcs.append(tc("TS-07", "Akun", "Hapus akun berhasil", "P0", "Keamanan", "Manual",
    "Akun kedua siap; rules mengizinkan penghapusan.",
    "1. Buka Profil.\n2. Pilih Hapus Akun.\n3. Konfirmasi.",
    "Akun kedua", "Akun terhapus; kembali ke Login; data akun tidak bisa diakses.",
    catatan="Status lama: Gagal BUG-11 karena rules. PR #83 ada; rules belum diverifikasi."))
tcs.append(tc("TS-07", "Akun", "Hapus akun dibatalkan", "P1", "Fungsional", "Manual",
    "Sudah login.",
    "1. Buka dialog Hapus Akun.\n2. Tekan Batal.",
    "Akun uji", "Dialog tertutup; akun dan profil tetap ada."))
tcs.append(tc("TS-07", "Regresi", "Panduan Cara membaca tidak ada", "P1", "Regresi", "Manual",
    "Buka detail outfit.",
    "1. Buka Outfit Tersimpan.\n2. Buka detail.\n3. Cari panduan Cara membaca.",
    "Satu outfit", "Panduan tidak ditemukan; tab tetap berfungsi.",
    status="Lulus", actual="Test outfit_detail_test.dart memastikan panduan tidak ada.",
    bukti="test/outfit_detail_test.dart; raw/flutter-test.txt; PR #88"))
tcs.append(tc("TS-07", "Keamanan", "Logout menutup akses privat", "P1", "Keamanan", "Manual",
    "Sudah login.",
    "1. Logout.\n2. Coba kembali ke Home/Profil.\n3. Restart aplikasi.",
    "Akun uji", "Tidak bisa membuka layar privat; tetap di Login."))

# TS-08 Kompatibilitas
tcs.append(tc("TS-08", "Tampilan", "Layar lebar 390 px", "P1", "Kompatibilitas", "Manual",
    "Emulator/perangkat 390 px.",
    "1. Buka Home, Scan, Hasil, Lemari, Outfit.\n2. Periksa overflow.",
    "390 x 844", "Tidak ada overflow; teks terbaca."))
tcs.append(tc("TS-08", "Tampilan", "Layar lebar 768 px", "P1", "Kompatibilitas", "Manual",
    "Emulator tablet 768 px.",
    "1. Buka layar utama.\n2. Putar orientasi.\n3. Periksa layout.",
    "768 x 1024", "Layout menyesuaikan; tidak ada elemen terpotong."))
tcs.append(tc("TS-08", "Tampilan", "Layar lebar 1024 px", "P2", "Kompatibilitas", "Manual",
    "Emulator tablet besar.",
    "1. Buka Home dan Detail.\n2. Periksa proporsi.",
    "1024 x 1366", "Tidak ada overflow; konten tetap terbaca."))
tcs.append(tc("TS-08", "Tampilan", "Orientasi landscape", "P1", "Kompatibilitas", "Manual",
    "Perangkat/emulator.",
    "1. Buka Home.\n2. Putar ke landscape.\n3. Buka Detail.",
    "Landscape", "Tidak ada overflow; navigasi tetap berfungsi."))
tcs.append(tc("TS-08", "Tampilan", "Form edit 320 px", "P1", "Kompatibilitas", "Manual",
    "Layar sempit 320 px.",
    "1. Buka edit atribut.\n2. Buka semua chip/dropdown.",
    "320 px", "Tidak ada overflow; tombol simpan dapat ditekan."))
tcs.append(tc("TS-08", "Perangkat", "Android 13", "P1", "Kompatibilitas", "Manual",
    "APK 2019; SM-A325F Android 13.",
    "1. Jalankan alur utama.\n2. Catat versi Android dan hasil.",
    "SM-A325F", "Alur utama berjalan; tidak ada crash."))

# TS-09 Error handling
tcs.append(tc("TS-09", "Kamera", "Izin kamera ditolak", "P1", "Error Handling", "Manual",
    "Izin kamera dicabut.",
    "1. Buka scan.\n2. Pilih Jangan izinkan.\n3. Amati pesan.",
    "Izin ditolak", "Pesan dan tombol Buka Pengaturan tampil; tidak crash.",
    catatan="Status lama: Lulus, tetapi dialog muncul dua kali (BUG-05)."))
tcs.append(tc("TS-09", "Model", "Model TFLite gagal dimuat", "P1", "Error Handling", "Manual",
    "APK tanpa aset model atau model rusak.",
    "1. Buka scan.\n2. Pilih foto.\n3. Tunggu analisis.",
    "Model tidak tersedia", "Pesan Analisis gagal; rekomendasi fallback tetap aman; tidak crash.",
    catatan="Status lama: Lulus diuji dengan APK tanpa .tflite."))
tcs.append(tc("TS-09", "Gambar", "Gambar rusak atau gagal decode", "P2", "Error Handling", "Manual",
    "File gambar rusak.",
    "1. Pilih file rusak dari galeri.\n2. Tunggu hasil.",
    "File rusak", "Pesan gagal membaca gambar; tidak crash."))
tcs.append(tc("TS-09", "Database", "Database asset hilang/korup", "P2", "Error Handling", "Manual",
    "Salinan aplikasi tanpa database valid.",
    "1. Buka aplikasi.\n2. Coba scan dan buka lemari.",
    "DB korup", "Pesan error yang jelas; tidak kehilangan data pengguna tanpa peringatan."))
tcs.append(tc("TS-09", "Firebase", "Firestore offline/permission-denied", "P1", "Error Handling", "Manual",
    "Internet mati atau rules menolak.",
    "1. Buka aplikasi.\n2. Coba simpan preferensi.\n3. Amati UI.",
    "Tanpa jaringan/akses", "Data lokal tetap dipakai; notifikasi/error tampil; tidak crash."))
tcs.append(tc("TS-09", "Penyimpanan", "Penyimpanan hampir penuh", "P2", "Error Handling", "Manual",
    "Perangkat uji dengan ruang terbatas.",
    "1. Isi penyimpanan sampai tersisa sedikit.\n2. Scan dan simpan item.",
    "Ruang < 200 MB", "Pesan error yang jelas; tidak crash; data lama tidak rusak.",
    catatan="Status lama: Belum; pengisian penuh berisiko pada perangkat pribadi."))

# TS-10 Regresi
tcs.append(tc("TS-10", "Regresi", "flutter analyze bersih", "P0", "Regresi", "Otomatis",
    "Flutter SDK dan dependensi tersedia.",
    "1. Jalankan flutter analyze.\n2. Catat hasil.",
    "Source dev",
    "No issues found.",
    status="Lulus", actual="No issues found pada branch fix/formality-16-14.",
    bukti="raw/flutter-analyze.txt"))
tcs.append(tc("TS-10", "Regresi", "Seluruh flutter test lulus", "P0", "Regresi", "Otomatis",
    "Dependensi terpasang.",
    "1. Jalankan flutter test.\n2. Catat jumlah dan status.",
    "Source dev",
    "Semua test lulus.",
    status="Lulus", actual="215 test lulus di dev setelah PR #89; 213 test pada paket bukti APK 2019.",
    bukti="raw/flutter-test.txt"))
tcs.append(tc("TS-10", "Build", "Build APK debug", "P1", "Regresi", "Otomatis",
    "Flutter SDK dan Android SDK tersedia.",
    "1. Jalankan flutter build apk --debug.\n2. Pasang APK.\n3. Buka aplikasi.",
    "Build debug",
    "APK terbangun dan dapat dibuka.",
    status="Belum", actual="APK 2019 terpasang, tetapi build ulang tidak dicatat pada sesi ini.",
    bukti="raw/device-info.txt"))
tcs.append(tc("TS-10", "Model", "Hash dan label model benar", "P1", "Regresi", "Otomatis",
    "File model tersedia.",
    "1. Hitung SHA-256.\n2. Baca labels.txt.\n3. Cocokkan dengan model.",
    "Aset model",
    "Hash dan 8 label sesuai.",
    status="Lulus", actual="SHA-256 f87ee...def7; 8 label; 6.184.812 byte.",
    bukti="raw/model-info.txt"))
tcs.append(tc("TS-10", "Database", "Integritas database aset", "P1", "Regresi", "Otomatis",
    "Database aset tersedia.",
    "1. Buka database.\n2. Jalankan PRAGMA integrity_check dan foreign_key_check.",
    "fashion_app.db",
    "Integritas ok; foreign key kosong.",
    status="Lulus", actual="user_version 7; integrity ok; foreign_key_check kosong.",
    bukti="raw/database-summary.txt"))

# TS-11 Database dan migrasi
tcs.append(tc("TS-11", "Database", "Versi database APK", "P0", "Data", "Otomatis",
    "Database APK 2019.",
    "1. Ambil database perangkat.\n2. Baca PRAGMA user_version.",
    "fashion_app.db",
    "Versi 7 untuk APK 2019.",
    status="Lulus", actual="user_version=7.",
    bukti="raw/database-summary.txt"))
tcs.append(tc("TS-11", "Database", "Foreign key dan integritas", "P0", "Data", "Otomatis",
    "Database APK.",
    "1. Jalankan foreign_key_check.\n2. Jalankan integrity_check.",
    "fashion_app.db",
    "Tidak ada pelanggaran FK; integrity ok.",
    status="Lulus", actual="foreign_key_check kosong; integrity ok.",
    bukti="raw/database-summary.txt"))
tcs.append(tc("TS-11", "Migrasi", "Migrasi v2/v5/v9", "P1", "Regresi", "Otomatis",
    "Test database tersedia.",
    "1. Jalankan test local_db/migrasi.\n2. Periksa data lama dan owner_uid.",
    "Database lama",
    "Migrasi selesai; data lama tidak hilang.",
    status="Lulus", actual="Test migrasi lulus di suite Flutter.",
    bukti="test/local_db_test.dart; raw/flutter-test.txt"))
tcs.append(tc("TS-11", "Data", "Data terpisah per owner_uid", "P0", "Keamanan", "Otomatis",
    "Test local_db tersedia.",
    "1. Buat data dua uid.\n2. Baca wardrobe/outfit per uid.\n3. Hapus uid A.",
    "Akun A dan B",
    "Data tidak tercampur; hapus A tidak menghapus B.",
    status="Lulus", actual="Test account_scope/local_db lulus.",
    bukti="test/account_scope_test.dart; test/local_db_test.dart"))
tcs.append(tc("TS-11", "Backup", "Backup/restore database", "P2", "Data", "Manual",
    "Peralatan adb dan file database.",
    "1. Backup database.\n2. Hapus aplikasi.\n3. Pasang lagi dan restore.",
    "DB uji",
    "Data dapat dipulihkan sesuai prosedur; tidak ada data pengguna lain.",
    status="Belum", catatan="Belum diuji; jangan gunakan data pribadi."))

# TS-12 Kualitas ML
tcs.append(tc("TS-12", "ML", "Accuracy model 8 kelas pada katalog", "P0", "ML", "Evaluasi",
    "Test set katalog 2.713 foto.",
    "1. Jalankan 15_eval_pencocokan_jenis.py.\n2. Baca accuracy.",
    "2.713 foto katalog",
    "Accuracy 87,43 persen.",
    status="Lulus", actual="0,8743 (87,43 persen).",
    bukti="raw/eval-katalog-8kelas/m6_4_pencocokan_jenis_summary.json; 04-akurasi-katalog-8-kelas.md",
    catatan="Bukan foto lapangan; split dibuat ulang dari notebook."))
tcs.append(tc("TS-12", "ML", "Macro F1 model 8 kelas", "P0", "ML", "Evaluasi",
    "Test set katalog.",
    "1. Jalankan evaluasi.\n2. Baca macro F1.",
    "2.713 foto katalog",
    "Macro F1 79,65 persen.",
    status="Lulus", actual="0,7965 (79,65 persen).",
    bukti="raw/eval-katalog-8kelas/m6_4_pencocokan_jenis_summary.json"))
tcs.append(tc("TS-12", "ML", "Top-3 model 8 kelas", "P1", "ML", "Evaluasi",
    "Test set katalog.",
    "1. Jalankan evaluasi.\n2. Baca top-3.",
    "2.713 foto katalog",
    "Top-3 98,12 persen.",
    status="Lulus", actual="0,9812 (98,12 persen).",
    bukti="raw/eval-katalog-8kelas/m6_4_pencocokan_jenis_summary.json"))
tcs.append(tc("TS-12", "ML", "Kelas lemah one piece dan outerwear", "P1", "ML", "Evaluasi",
    "Confusion matrix dan per-class report.",
    "1. Baca F1 per kelas.\n2. Catat kelas di bawah 0,60.",
    "2.713 foto katalog",
    "one piece F1 0,4314; outerwear F1 0,5738; tidak diklaim selesai.",
    status="Lulus", actual="one piece 0,4314; outerwear 0,5738.",
    bukti="raw/eval-katalog-8kelas/m6_4_pencocokan_jenis_report.txt"))
tcs.append(tc("TS-12", "ML", "Ambang 0,70 di aplikasi", "P0", "ML", "Evaluasi",
    "Hasil evaluasi threshold.",
    "1. Baca threshold sweep.\n2. Catat pakaian lolos dan akurasi.",
    "Ambang 0,70",
    "Pakaian lolos 87,48 persen; akurasi yang lolos 92,36 persen.",
    status="Lulus", actual="Lolos 87,48 persen; akurasi 92,36 persen; 156 salah tapi yakin.",
    bukti="raw/eval-katalog-8kelas/m6_4_pencocokan_jenis_threshold_sweep.csv"))
tcs.append(tc("TS-12", "Warna", "Akurasi warna LCh", "P1", "ML", "Evaluasi",
    "45 foto berlabel.",
    "1. Jalankan validasi warna.\n2. Baca 16 dan 14 warna.",
    "45 foto",
    "LCh 71,1 persen (16 warna) dan 73,3 persen (14 warna).",
    status="Lulus", actual="71,1 persen; 73,3 persen; sampel kecil.",
    bukti="ml/reports/validasi-warna-m62.md; PR #75",
    catatan="Belum holdout independen; bukan field test."))
tcs.append(tc("TS-12", "MLP", "MLP tidak dipakai di runtime", "P1", "ML", "Evaluasi",
    "Kode aplikasi.",
    "1. Cari pemanggilan model3 di lib/.\n2. Periksa jalur skor.",
    "Source app",
    "Tidak ada inferensi MLP; skor memakai tabel ml_pair_score.",
    status="Tidak berlaku", actual="MLP hanya notebook; aplikasi memakai lookup tabel.",
    bukti="lib/services/outfit_engine.dart; model3_mlp_notebook_metrics.json"))
tcs.append(tc("TS-12", "Segmenter", "Segmenter belum terintegrasi", "P1", "ML", "Evaluasi",
    "Kode dan aset.",
    "1. Cari aset segmenter.\n2. Cari pemanggilan di lib/.",
    "Source app",
    "Tidak ada model/segmenter; tidak diklaim aktif.",
    status="Belum", actual="Belum ada model student dan integrasi.",
    bukti="03-klaim-qa-dan-celah-bukti.md"))

# TS-13 Keamanan dan privasi
tcs.append(tc("TS-13", "Keamanan", "Tidak ada rahasia di repo", "P1", "Keamanan", "Manual",
    "Akses repo.",
    "1. Cari google-services.json, API key, database pengguna.\n2. Periksa git history.",
    "Repo",
    "Tidak ada rahasia/PII di commit.",
    status="Belum", catatan="Perlu audit repo sebelum rilis."))
tcs.append(tc("TS-13", "Firebase", "Rules membatasi per uid", "P0", "Keamanan", "Manual",
    "Rules sudah di-deploy.",
    "1. Login akun A.\n2. Coba baca/tulis dokumen B.\n3. Cek hasil.",
    "Dua akun",
    "Akses lintas uid ditolak; akun sendiri diizinkan.",
    status="Belum", catatan="Belum ada bukti deploy/Console."))
tcs.append(tc("TS-13", "Privasi", "Foto dan lemari tetap lokal", "P1", "Keamanan", "Manual",
    "Aplikasi berjalan.",
    "1. Scan dan simpan item.\n2. Periksa traffic/Console.\n3. Cari foto/outfit.",
    "Satu item",
    "Foto dan lemari tidak dikirim ke Firestore.",
    status="Belum", catatan="Kode menunjukkan lokal; belum ada bukti network/Console."))
tcs.append(tc("TS-13", "Akun", "Hapus data akun", "P1", "Keamanan", "Manual",
    "Dua akun; rules mengizinkan.",
    "1. Hapus akun A.\n2. Coba login A.\n3. Cek data lokal/cloud.",
    "Akun A",
    "Akun dan data terkait tidak dapat diakses lagi.",
    status="Belum", catatan="Bergantung rules dan Firestore."))

# TS definitions
ts_defs = [
    ("TS-01", "Autentikasi & Sesi", "Login, logout, sesi, dan akses akun",
     "Memastikan autentikasi Google dan sesi aman serta konsisten.",
     "Login, logout, restart, akun berbeda, rute privat.",
     "P0", "Belum",
     "raw/flutter-test.txt; test/login_offline_test.dart; hasil-uji-fungsional.md",
     "Login Google lama lulus; login offline/perbaikan PR #82 belum diuji ulang."),
    ("TS-02", "Onboarding & Startup", "Onboarding dan navigasi awal",
     "Memastikan onboarding tidak berulang dan sesi langsung ke Home.",
     "Onboarding, lewati, restart, sesi aktif.",
     "P0", "Belum",
     "test/login_dev_mode_test.dart; hasil-uji-fungsional.md",
     "BUG-02 onboarding berulang; PR #80 sudah ada."),
    ("TS-03", "Scan, Kamera & Klasifikasi", "Kamera, crop, deteksi, koreksi",
     "Memastikan foto dapat diproses dan hasil model dapat dikoreksi.",
     "Kamera, galeri, crop, confidence, warna, EXIF.",
     "P0", "Belum",
     "raw/eval-katalog-8kelas/; test/photo_intake_test.dart; test/color_extractor_test.dart",
     "Model 8 kelas; akurasi katalog 87,43 persen."),
    ("TS-04", "Lemari & Atribut", "Tambah, lihat, edit, hapus item",
     "Memastikan data lemari akurat dan terpisah per akun.",
     "Tambah, thumbnail, filter, detail, edit, hapus, restart.",
     "P0", "Belum",
     "test/local_db_test.dart; test/clothing_detail_test.dart",
     "Beberapa alur lulus build lama; BUG-06/07 perlu verifikasi."),
    ("TS-05", "Rekomendasi & Outfit", "Skor, simpan, riwayat, detail",
     "Memastikan rekomendasi dan outfit tersimpan berfungsi.",
     "Rekomendasi, alasan, simpan, detail, riwayat, edit/hapus.",
     "P0", "Belum",
     "test/recommendation_actions_test.dart; test/saved_outfit_card_test.dart",
     "BUG-04 red screen sudah diperbaiki PR #81; perlu bukti APK 2019."),
    ("TS-06", "Firebase & Preferensi", "Preferensi lokal/cloud dan offline",
     "Memastikan metadata preferensi aman, lokal-first, dan tidak mengirim foto.",
     "Simpan outfit, upload, offline, cloud newer, permission-denied.",
     "P0", "Belum",
     "test/preference_sync_test.dart; user_preferences.dart; 03-klaim-qa-dan-celah-bukti.md",
     "Belum ada bukti Console; akun demo belum punya outfit."),
    ("TS-07", "Profil, Admin & Akun", "Profil, edit, admin, hapus akun",
     "Memastikan profil aman dan fitur admin/panduan lama tidak muncul.",
     "Profil, edit, admin removal, hapus akun, cara membaca.",
     "P0", "Sebagian",
     "test/profile_actions_test.dart; test/outfit_detail_test.dart",
     "Admin dan Cara membaca lulus test; edit/hapus akun belum diuji ulang."),
    ("TS-08", "Kompatibilitas & Tampilan", "Ukuran layar, orientasi, perangkat",
     "Memastikan UI tidak overflow di berbagai layar.",
     "390/768/1024 px, landscape, 320 px, Android 13.",
     "P1", "Belum",
     "test/clothing_detail_test.dart; test/pill_chip_test.dart",
     "Baru satu perangkat; target tiga perangkat."),
    ("TS-09", "Error Handling & Recovery", "Kamera, model, gambar, DB, storage",
     "Memastikan kegagalan perangkat ditangani tanpa crash.",
     "Izin, model hilang, gambar rusak, DB korup, storage.",
     "P1", "Belum",
     "hasil-uji-fungsional.md; test/camera_error_test.dart",
     "BUG-05 izin kamera; TC-19 model hilang lulus build lama."),
    ("TS-10", "Regresi Otomatis & Build", "Analyze, test, build, aset",
     "Menjaga kualitas source dan aset model/database.",
     "Analyze, test, build, hash model, DB integrity.",
     "P0", "Sebagian",
     "raw/flutter-analyze.txt; raw/flutter-test.txt; raw/model-info.txt",
     "215 test di dev setelah PR #89; 213 test pada paket APK 2019."),
    ("TS-11", "Database & Migrasi", "Versi, FK, migrasi, owner, backup",
     "Memastikan database valid dan data tidak tercampur.",
     "v7, integrity, migrasi, owner_uid, backup.",
     "P0", "Sebagian",
     "raw/database-summary.txt; test/local_db_test.dart",
     "APK v7; v9 hanya branch lokal."),
    ("TS-12", "Kualitas ML & Data", "Akurasi, warna, MLP, segmenter",
     "Memisahkan metrik yang sah dari klaim yang belum terbukti.",
     "Katalog 8 kelas, threshold, LCh, MLP, segmenter.",
     "P0", "Sebagian",
     "raw/eval-katalog-8kelas/; ml/reports/validasi-warna-m62.md; 04-akurasi-katalog-8-kelas.md",
     "Accuracy 87,43 persen adalah katalog, bukan lapangan."),
    ("TS-13", "Keamanan & Privasi", "Rahasia, rules, data lokal, hapus akun",
     "Memastikan data pengguna tidak bocor dan aturan akses benar.",
     "Secrets, rules, foto lokal, hapus data.",
     "P0", "Belum",
     "03-klaim-qa-dan-celah-bukti.md; test/account_scope_test.dart",
     "Belum ada bukti deploy rules/Console."),
]

# Buat workbook
wb = Workbook()
wb.properties.title = "TS/TC Sera-Z"
wb.properties.subject = "Test Scenario dan Test Case aplikasi Sera-Z"
wb.properties.creator = "Tim Sera-Z"
wb.properties.description = "Dokumen QA untuk APK 2019 dan source dev."


def title(ws, text, ncols, subtitle=""):
    ws.merge_cells(start_row=1, start_column=1, end_row=1, end_column=ncols)
    c = ws.cell(row=1, column=1, value=text)
    c.font = Font(name="Calibri", size=16, bold=True, color=WHITE)
    c.fill = PatternFill("solid", fgColor=NAVY)
    c.alignment = Alignment(horizontal="left", vertical="center", indent=1)
    ws.row_dimensions[1].height = 30
    if subtitle:
        ws.merge_cells(start_row=2, start_column=1, end_row=2, end_column=ncols)
        c = ws.cell(row=2, column=1, value=subtitle)
        c.font = Font(name="Calibri", size=10, italic=True, color="404040")
        c.alignment = Alignment(horizontal="left", vertical="center", indent=1)
        ws.row_dimensions[2].height = 20


def header(ws, row, headers):
    for i, value in enumerate(headers, 1):
        c = ws.cell(row=row, column=i, value=value)
        c.font = Font(name="Calibri", size=10, bold=True, color=WHITE)
        c.fill = PatternFill("solid", fgColor=NAVY)
        c.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
        c.border = BORDER
    ws.row_dimensions[row].height = 30


def widths(ws, values):
    for col, width in values.items():
        ws.column_dimensions[col].width = width


def body(ws, first_row, last_row, ncols):
    for row in range(first_row, last_row + 1):
        for col in range(1, ncols + 1):
            c = ws.cell(row=row, column=col)
            c.font = Font(name="Calibri", size=9)
            c.border = BORDER
            c.alignment = Alignment(vertical="top", wrap_text=True)


# Sheet 1: Petunjuk
ws = wb.active
ws.title = "Petunjuk"
ws.sheet_view.showGridLines = False
widths(ws, {"A": 28, "B": 105})
title(ws, "Sera-Z - Test Scenario dan Test Case", 2,
      "Versi 1.0 | 14 Desember 2026 | QA/QC")
rows = [
    ("Tujuan", "Dokumen kerja untuk merencanakan, menjalankan, dan membuktikan pengujian aplikasi Sera-Z."),
    ("Snapshot", "APK 2019; dev 51cc7bc; perangkat SM-A325F Android 13. Source dev setelah PR #89 memiliki 215 test."),
    ("TS", "Test Scenario: kelompok perilaku yang diuji. Satu TS berisi beberapa TC."),
    ("TC", "Test Case: langkah konkret, data, hasil yang diharapkan, status, dan bukti."),
    ("Status TC", "Belum dijalankan, Lulus, Gagal, Belum, Tidak berlaku."),
    ("Status TS", "Belum, Sebagian, Lulus, Tidak berlaku."),
    ("Prioritas", "P0 wajib sebelum presentasi/rilis; P1 penting; P2 tambahan."),
    ("Jenis", "Fungsional, Regresi, Keamanan, Kompatibilitas, Error Handling, Data, ML."),
    ("Otomasi", "Manual, Otomatis, Evaluasi. Evaluasi berarti pengujian model/data, bukan UI."),
    ("Bukti", "Gunakan path relatif dari paket bukti. Jangan meng-commit foto/UID/email/database pengguna."),
    ("Aturan", "Jangan mengubah ID yang sudah ada. Tambahkan TC baru dengan ID berikutnya."),
    ("Batas klaim", "Akurasi 87,43 persen adalah test katalog 2.713 foto, bukan field test. 94,34 persen adalah model 9 kelas lama."),
    ("Cara update", "Isi Hasil Aktual dan Bukti setelah TC dijalankan. Ubah Status hanya berdasarkan bukti."),
    ("Penguji", "Semua anggota tim boleh menjalankan dan memahami semua TC; tidak ada pembagian pemahaman per orang."),
]
start = 4
for i, (k, v) in enumerate(rows, start):
    ws.cell(row=i, column=1, value=k).font = Font(bold=True)
    ws.cell(row=i, column=1).fill = PatternFill("solid", fgColor=BLUE)
    ws.cell(row=i, column=1).border = BORDER
    ws.cell(row=i, column=1).alignment = Alignment(vertical="top", wrap_text=True)
    ws.cell(row=i, column=2, value=v).font = Font(size=10)
    ws.cell(row=i, column=2).border = BORDER
    ws.cell(row=i, column=2).alignment = Alignment(vertical="top", wrap_text=True)
    ws.row_dimensions[i].height = 30 if len(v) < 100 else 45

# Sheet 2: TS
ws = wb.create_sheet("TS")
ws.sheet_view.showGridLines = False
headers = ["ID TS", "Modul", "Skenario", "Tujuan", "Cakupan", "Prioritas", "Jumlah TC", "Status", "Bukti/Acuan", "Catatan"]
title(ws, "Test Scenario", len(headers), "Satu TS = satu kelompok perilaku. Status diisi setelah eksekusi.")
header(ws, 3, headers)
ts_first = 4
ts_last = ts_first + len(ts_defs) - 1
for i, d in enumerate(ts_defs, ts_first):
    count = sum(1 for t in tcs if t["ts"] == d[0])
    values = [d[0], d[1], d[2], d[3], d[4], d[5], count, d[6], d[7], d[8]]
    for j, value in enumerate(values, 1):
        ws.cell(row=i, column=j, value=value)
    ws.row_dimensions[i].height = 48
body(ws, ts_first, ts_last, len(headers))
widths(ws, {"A": 10, "B": 24, "C": 32, "D": 42, "E": 42, "F": 9, "G": 9, "H": 12, "I": 45, "J": 48})
ws.freeze_panes = "A4"
ws.auto_filter.ref = "A3:J%d" % ts_last
ws.print_title_rows = "1:3"
ws.page_setup.orientation = "landscape"
ws.page_setup.fitToWidth = 1
ws.sheet_properties.pageSetUpPr.fitToPage = True
for row in range(ts_first, ts_last + 1):
    ws.cell(row=row, column=7).alignment = Alignment(horizontal="center", vertical="top")

# Sheet 3: TC
ws = wb.create_sheet("TC")
ws.sheet_view.showGridLines = False
headers = ["ID TC", "ID TS", "Modul", "Judul", "Prioritas", "Jenis", "Otomasi", "Prasyarat", "Langkah", "Data Uji", "Hasil Diharapkan", "Status", "Hasil Aktual", "Bukti", "Catatan"]
title(ws, "Test Case", len(headers), "Status default Belum dijalankan. Isi hasil aktual dan bukti setelah TC dijalankan.")
header(ws, 3, headers)
tc_first = 4
tc_last = tc_first + len(tcs) - 1
seen = {}
for i, t in enumerate(tcs, tc_first):
    ts_no = t["ts"].split("-")[1]
    seen[ts_no] = seen.get(ts_no, 0) + 1
    values = [
        "TC-%s-%02d" % (ts_no, seen[ts_no]),
        t["ts"], t["modul"], t["judul"], t["prioritas"], t["jenis"], t["otomasi"],
        t["prasyarat"], t["langkah"], t["data"], t["expected"], t["status"],
        t["actual"], t["bukti"], t["catatan"],
    ]
    for j, value in enumerate(values, 1):
        ws.cell(row=i, column=j, value=value)
    ws.row_dimensions[i].height = 54 if t["langkah"].count("\n") > 1 else 42
body(ws, tc_first, tc_last, len(headers))
widths(ws, {
    "A": 11, "B": 9, "C": 18, "D": 30, "E": 9, "F": 13, "G": 11,
    "H": 30, "I": 48, "J": 26, "K": 40, "L": 16, "M": 32, "N": 42, "O": 40,
})
ws.freeze_panes = "A4"
ws.auto_filter.ref = "A3:O%d" % tc_last
ws.print_title_rows = "1:3"
ws.page_setup.orientation = "landscape"
ws.page_setup.fitToWidth = 1
ws.sheet_properties.pageSetUpPr.fitToPage = True
for row in range(tc_first, tc_last + 1):
    ws.cell(row=row, column=5).alignment = Alignment(horizontal="center", vertical="top")
    ws.cell(row=row, column=12).alignment = Alignment(horizontal="center", vertical="top")
    ws.cell(row=row, column=12).font = Font(size=9, bold=True)

# Data validation status TC
dv = DataValidation(type="list", formula1='"%s"' % ",".join(STATUS_TC), allow_blank=False)
dv.error = "Pilih status dari daftar."
dv.errorTitle = "Status tidak valid"
ws.add_data_validation(dv)
dv.add("L%d:L%d" % (tc_first, tc_last))
# Conditional formatting TC
for status, color in [("Lulus", GREEN), ("Gagal", RED), ("Belum dijalankan", YELLOW), ("Tidak berlaku", GRAY)]:
    ws.conditional_formatting.add(
        "L%d:L%d" % (tc_first, tc_last),
        FormulaRule(formula=['$L%d="%s"' % (tc_first, status)],
                    fill=PatternFill("solid", fgColor=color)),
    )
for col, cond, color in [
    ("E", '"P0"', RED), ("E", '"P1"', YELLOW),
]:
    ws.conditional_formatting.add(
        "E%d:E%d" % (tc_first, tc_last),
        FormulaRule(formula=['$E%d=%s' % (tc_first, cond)],
                    fill=PatternFill("solid", fgColor=color)),
    )

# Sheet 4: Matriks
ws = wb.create_sheet("Matriks")
ws.sheet_view.showGridLines = False
title(ws, "Matriks Ringkasan", 9, "Matriks memakai formula; buka di Excel agar nilai terhitung.")
headers = ["ID TS", "Modul", "Jumlah TC", "Lulus", "Belum dijalankan", "Gagal", "Belum", "Tidak berlaku", "Prioritas"]
header(ws, 3, headers)
r = 4
for d in ts_defs:
    ws.cell(row=r, column=1, value=d[0])
    ws.cell(row=r, column=2, value=d[1])
    ws.cell(row=r, column=3, value="=COUNTIF(TC!$B$4:$B$200,A%d)" % r)
    ws.cell(row=r, column=4, value='=COUNTIFS(TC!$B$4:$B$200,A%d,TC!$L$4:$L$200,"Lulus")' % r)
    ws.cell(row=r, column=5, value='=COUNTIFS(TC!$B$4:$B$200,A%d,TC!$L$4:$L$200,"Belum dijalankan")' % r)
    ws.cell(row=r, column=6, value='=COUNTIFS(TC!$B$4:$B$200,A%d,TC!$L$4:$L$200,"Gagal")' % r)
    ws.cell(row=r, column=7, value='=COUNTIFS(TC!$B$4:$B$200,A%d,TC!$L$4:$L$200,"Belum")' % r)
    ws.cell(row=r, column=8, value='=COUNTIFS(TC!$B$4:$B$200,A%d,TC!$L$4:$L$200,"Tidak berlaku")' % r)
    ws.cell(row=r, column=9, value=d[5])
    r += 1
body(ws, 4, r - 1, 9)
widths(ws, {"A": 10, "B": 28, "C": 12, "D": 10, "E": 18, "F": 10, "G": 10, "H": 16, "I": 12})
ws.freeze_panes = "A4"
ws.auto_filter.ref = "A3:I%d" % (r - 1)

# Priority summary
r += 1
ws.cell(row=r, column=1, value="Prioritas").font = Font(bold=True, size=11)
ws.cell(row=r, column=2, value="Jumlah TC").font = Font(bold=True, size=11)
r += 1
for p in ["P0", "P1", "P2"]:
    ws.cell(row=r, column=1, value=p)
    ws.cell(row=r, column=2, value='=COUNTIF(TC!$E$4:$E$200,"%s")' % p)
    r += 1
ws.cell(row=r, column=1, value="Total")
ws.cell(row=r, column=2, value="=COUNT(TC!$A$4:$A$200)")
for row in range(r - 3, r + 1):
    for col in (1, 2):
        ws.cell(row=row, column=col).border = BORDER
        ws.cell(row=row, column=col).font = Font(size=10, bold=(row == r))

# Sheet 5: Bukti
ws = wb.create_sheet("Bukti")
ws.sheet_view.showGridLines = False
title(ws, "Indeks Bukti", 6, "Bukti harus dapat dibuka dan tidak berisi data pribadi.")
headers = ["ID", "Jenis", "Berkas/Sumber", "Status", "Dipakai untuk", "Catatan"]
header(ws, 3, headers)
ev = [
    ("EVD-01", "Build", "raw/flutter-analyze.txt", "Lulus", "TS-10", "No issues found."),
    ("EVD-02", "Test", "raw/flutter-test.txt", "Lulus", "TS-10", "213 test pada APK 2019; 215 test di dev setelah PR #89."),
    ("EVD-03", "Perangkat", "raw/device-info.txt", "Lulus", "TS-08, TS-10", "SM-A325F Android 13; APK 2019."),
    ("EVD-04", "Database", "raw/database-summary.txt", "Lulus", "TS-11", "v7; integrity ok; FK kosong."),
    ("EVD-05", "Model", "raw/model-info.txt", "Lulus", "TS-10, TS-12", "6.184.812 byte; SHA-256; 8 label."),
    ("EVD-06", "ML", "raw/eval-katalog-8kelas/", "Lulus", "TS-12", "Accuracy 87,43 persen; macro F1 79,65; top-3 98,12."),
    ("EVD-07", "ML", "raw/eval-katalog-8kelas/m6_4_pencocokan_jenis_threshold_sweep.csv", "Lulus", "TS-12", "Ambang 0,70."),
    ("EVD-08", "ML", "ml/reports/validasi-warna-m62.md", "Terbatas", "TS-12", "45 foto; belum holdout independen."),
    ("EVD-09", "QA lama", "Pembagian Tugas/hasil-uji-fungsional.md", "Sekunder", "TS-01..TS-09", "Build 0c49028; 25 lulus, 5 gagal, 4 belum."),
    ("EVD-10", "QA", "test/profile_actions_test.dart", "Lulus", "TS-07", "Admin Panel tidak ada."),
    ("EVD-11", "QA", "test/outfit_detail_test.dart", "Lulus", "TS-07", "Cara membaca tidak ada."),
    ("EVD-12", "Firebase", "Firestore Console", "Belum", "TS-06, TS-13", "Belum ada bukti upload/rules."),
    ("EVD-13", "Field test", "Foto lapangan", "Belum", "TS-12", "Belum ada; akurasi katalog bukan field test."),
    ("EVD-14", "PERINGATAN", "Jangan commit database/foto/UID", "Wajib", "Semua", "Data pengguna dan google-services.json tidak boleh masuk repo."),
]
for i, e in enumerate(ev, 4):
    for j, value in enumerate(e, 1):
        ws.cell(row=i, column=j, value=value)
    ws.row_dimensions[i].height = 34
body(ws, 4, 3 + len(ev), 6)
widths(ws, {"A": 10, "B": 14, "C": 62, "D": 14, "E": 22, "F": 55})
ws.freeze_panes = "A4"
ws.auto_filter.ref = "A3:F%d" % (3 + len(ev))

# Sheet 6: Riwayat
ws = wb.create_sheet("Riwayat")
ws.sheet_view.showGridLines = False
title(ws, "Riwayat Dokumen", 4, "Catat perubahan penting pada TS/TC.")
header(ws, 3, ["Versi", "Tanggal", "Perubahan", "Oleh"])
riwayat = [
    ("1.0", "2026-12-14", "Dokumen awal TS/TC Sera-Z; 13 skenario; status bukti APK 2019.", "Tim QA"),
    ("1.1", "2026-12-14", "Sinkronisasi temuan PR #87/#89: mapping formalitas 16 ke 14, 215 test dev.", "Tim QA"),
]
for i, row in enumerate(riwayat, 4):
    for j, value in enumerate(row, 1):
        ws.cell(row=i, column=j, value=value)
body(ws, 4, 3 + len(riwayat), 4)
widths(ws, {"A": 10, "B": 14, "C": 90, "D": 20})

# Simpan
wb.save(OUT)
print("Workbook:", OUT)
print("TS:", len(ts_defs), "TC:", len(tcs))
print("Sheet:", ", ".join(wb.sheetnames))

import 'dart:async';
import 'dart:io';

/// Fungsi pencarian alamat; bisa diganti di test.
typedef HostLookup = Future<List<InternetAddress>> Function(String host);

/// Memeriksa apakah perangkat bisa menjangkau internet.
///
/// Google Sign-In melaporkan kegagalan jaringan sebagai pembatalan, jadi
/// layar login tidak bisa membedakan "dibatalkan" dengan "tidak ada
/// koneksi". Pemeriksaan ini dipakai sebelum dan sesudah membuka Google
/// Sign-In supaya pengguna mendapat pesan yang jelas.
Future<bool> hasInternetConnection({
  HostLookup? lookup,
  Duration timeout = const Duration(seconds: 3),
}) async {
  try {
    final result = await (lookup ?? InternetAddress.lookup)(
      'accounts.google.com',
    ).timeout(timeout);
    return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
  } on SocketException {
    return false;
  } on TimeoutException {
    return false;
  }
}

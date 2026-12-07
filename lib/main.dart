import 'dart:async' show unawaited;

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show debugPrint, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';

import 'config/app_router.dart';
import 'config/app_theme.dart';
import 'services/camera_service.dart';
import 'services/providers.dart';
import 'services/runtime_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );

  // Firebase dimuat dari google-services.json pada Android. Bila berkas itu
  // belum ada, aplikasi tetap bisa dibuka untuk pengembangan UI, tetapi login
  // Google tidak akan berfungsi.
  try {
    await Firebase.initializeApp();
    firebaseReady = true;
  } catch (error) {
    firebaseReady = false;
    debugPrint('Firebase belum dikonfigurasi: $error');
  }

  _enableAndroidPhotoPicker();

  // Frame pertama tidak menunggu kamera maupun engine ML. Keduanya dimulai
  // setelah frame pertama agar splash bisa tampil lebih cepat.
  final container = ProviderContainer();
  runApp(
    UncontrolledProviderScope(container: container, child: const SeraZApp()),
  );
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(CameraService.init());
    unawaited(container.read(engineLoadProvider.future));
  });
}

/// Memakai Android Photo Picker agar pemilih foto tampil sebagai lembar foto,
/// bukan daftar "Buka dari". Android 16 ke atas selalu memakainya.
void _enableAndroidPhotoPicker() {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
  final implementation = ImagePickerPlatform.instance;
  if (implementation is ImagePickerAndroid) {
    implementation.useAndroidPhotoPicker = true;
  }
}

class SeraZApp extends StatelessWidget {
  const SeraZApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Sera-Z',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: appRouter,
    );
  }
}

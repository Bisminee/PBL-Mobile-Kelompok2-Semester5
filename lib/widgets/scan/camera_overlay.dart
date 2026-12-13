import 'dart:math' as math;

import 'package:camera/camera.dart' show FlashMode;
import 'package:flutter/material.dart';

import '../../config/app_text_styles.dart';
import '../common/circle_icon_button.dart';

/// Lapisan di atas preview kamera: tombol tutup, label "AI SCAN",
/// kotak panduan tengah, dan petunjuk posisi pakaian.
///
/// Kotak panduan berbentuk 3:4 karena pakaian seperti celana panjang dan dress
/// butuh ruang vertikal lebih banyak daripada kotak persegi.
///
/// Hanya tampilan; aksi kamera dikirim lewat callback dari `CameraScreen`.
class CameraOverlay extends StatelessWidget {
  const CameraOverlay({
    super.key,
    required this.onClose,
    required this.flashMode,
    required this.onFlash,
  });

  final VoidCallback onClose;
  final FlashMode flashMode;
  final VoidCallback onFlash;

  static const _dim = Color(0x99000000);

  @override
  Widget build(BuildContext context) {
    return Stack(children: [_topBar(), _guideBox(), _hint()]);
  }

  Widget _topBar() {
    return Positioned(
      top: 8,
      left: 20,
      right: 20,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CircleIconButton(
            icon: Icons.close,
            background: _dim,
            iconColor: Colors.white,
            onPressed: onClose,
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: _dim,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const CircleAvatar(radius: 3, backgroundColor: Colors.white),
                const SizedBox(width: 8),
                Text(
                  'AI SCAN',
                  style: AppTextStyles.mono(10, color: Colors.white),
                ),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: switch (flashMode) {
              FlashMode.off => 'Nyalakan flash otomatis',
              FlashMode.auto => 'Nyalakan flash terus',
              FlashMode.always => 'Matikan flash',
              FlashMode.torch => 'Matikan lampu',
            },
            child: CircleIconButton(
              icon: switch (flashMode) {
                FlashMode.off => Icons.flash_off,
                FlashMode.auto => Icons.flash_auto,
                FlashMode.always || FlashMode.torch => Icons.flash_on,
              },
              background: _dim,
              iconColor: Colors.white,
              onPressed: onFlash,
            ),
          ),
        ],
      ),
    );
  }

  Widget _guideBox() {
    return Positioned.fill(
      top: 72,
      bottom: 78,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // 3:4 memberi ruang vertikal untuk celana panjang dan dress.
          const ratio = 3 / 4;
          final maxWidth = math.max(0.0, constraints.maxWidth - 48);
          final maxHeight = math.max(0.0, constraints.maxHeight - 24);
          var height = maxHeight;
          var width = height * ratio;
          if (width > maxWidth) {
            width = maxWidth;
            height = width / ratio;
          }
          final box = Rect.fromCenter(
            center: Offset(constraints.maxWidth / 2, constraints.maxHeight / 2),
            width: width,
            height: height,
          );
          return IgnorePointer(
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _GuideMaskPainter(box)),
                ),
                Positioned.fromRect(
                  rect: box,
                  child: Container(
                    key: const Key('camera-guide-box'),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _hint() {
    return Positioned(
      bottom: 24,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: const Color(0xFF6E6E73),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'Letakkan pakaian di dalam kotak',
            style: AppTextStyles.labelBold.copyWith(color: Colors.white),
          ),
        ),
      ),
    );
  }
}

/// Menggelapkan area preview di luar kotak panduan.
class _GuideMaskPainter extends CustomPainter {
  const _GuideMaskPainter(this.hole);

  final Rect hole;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = Path()..addRect(Offset.zero & size);
    final inner = Path()
      ..addRRect(RRect.fromRectAndRadius(hole, const Radius.circular(24)));
    canvas.drawPath(
      Path.combine(PathOperation.difference, outer, inner),
      Paint()..color = const Color(0x73000000),
    );
  }

  @override
  bool shouldRepaint(covariant _GuideMaskPainter oldDelegate) =>
      oldDelegate.hole != hole;
}

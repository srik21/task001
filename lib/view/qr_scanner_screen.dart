import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../controller/product_controller.dart';

class QrScannerScreen extends StatelessWidget {
  final ProductController controller = Get.find();

  QrScannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Scan Product ID", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          // Use Obx with the custom isFlashOn boolean
          Obx(() => IconButton(
            icon: Icon(
              controller.isFlashOn.value ? Icons.flash_on : Icons.flash_off,
              color: controller.isFlashOn.value ? Colors.yellow : Colors.white,
            ),
            onPressed: () => controller.toggleFlash(),
          )),
          IconButton(
            icon: const Icon(Icons.flip_camera_ios, color: Colors.white),
            onPressed: () => controller.scannerController.switchCamera(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: controller.scannerController,
            onDetect: (capture) {
              final List<Barcode> barcodes = capture.barcodes;
              if (barcodes.isNotEmpty) {
                final String? code = barcodes.first.rawValue;
                if (code != null) {
                  controller.searchProduct(code);
                  Get.back();
                  Get.snackbar(
                    "QR Detected",
                    "ID: $code",
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.blueAccent,
                    colorText: Colors.white,
                  );
                }
              }
            },
          ),
          _buildScannerOverlay(context),
        ],
      ),
    );
  }

  Widget _buildScannerOverlay(BuildContext context) {
    return Stack(
      children: [
        ColorFiltered(
          colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.6), BlendMode.srcOut),
          child: Stack(
            children: [
              Container(decoration: const BoxDecoration(color: Colors.black, backgroundBlendMode: BlendMode.dstOut)),
              Align(
                alignment: Alignment.center,
                child: Container(
                  height: 250, width: 250,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
                ),
              ),
            ],
          ),
        ),
        Align(
          alignment: Alignment.center,
          child: CustomPaint(
            foregroundPainter: _BorderPainter(),
            child: const SizedBox(width: 260, height: 260),
          ),
        ),
        const Align(alignment: Alignment.center, child: _ScanLineAnimation()),
      ],
    );
  }
}

class _ScanLineAnimation extends StatefulWidget {
  const _ScanLineAnimation();
  @override
  State<_ScanLineAnimation> createState() => _ScanLineAnimationState();
}

class _ScanLineAnimationState extends State<_ScanLineAnimation> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  @override
  void initState() {
    super.initState();
    _animController = AnimationController(duration: const Duration(seconds: 2), vsync: this)..repeat(reverse: true);
  }
  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animController,
      builder: (context, child) {
        return Container(
          width: 230, height: 250,
          alignment: Alignment(0, _animController.value * 2 - 1),
          child: Container(
            width: 230, height: 2,
            decoration: BoxDecoration(
              color: Colors.blueAccent,
              boxShadow: [BoxShadow(color: Colors.blueAccent.withOpacity(0.5), blurRadius: 10, spreadRadius: 2)],
            ),
          ),
        );
      },
    );
  }
}

class _BorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.blueAccent..strokeWidth = 5..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    final path = Path();
    const double len = 30;
    path.moveTo(0, len); path.lineTo(0, 0); path.lineTo(len, 0);
    path.moveTo(size.width - len, 0); path.lineTo(size.width, 0); path.lineTo(size.width, len);
    path.moveTo(size.width, size.height - len); path.lineTo(size.width, size.height); path.lineTo(size.width - len, size.height);
    path.moveTo(len, size.height); path.lineTo(0, size.height); path.lineTo(0, size.height - len);
    canvas.drawPath(path, paint);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
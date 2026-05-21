import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../providers/service_providers.dart';
import '../../widgets/buttons/app_button.dart';
import '../../../core/theme/app_theme.dart';

class QRScannerScreen extends ConsumerStatefulWidget {
  const QRScannerScreen({super.key});

  @override
  ConsumerState<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends ConsumerState<QRScannerScreen> {
  MobileScannerController? _controller;
  bool _isProcessing = false;
  bool _hasScanned = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  void _initCamera() {
    try {
      _controller = MobileScannerController(
        detectionSpeed: DetectionSpeed.normal,
        facing: CameraFacing.back,
      );
    } catch (e) {
      // Camera not available (e.g., web or emulator)
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan QR Code'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          if (_controller != null) ...[
            IconButton(
              icon: const Icon(Icons.flash_on_rounded),
              onPressed: () => _controller!.toggleTorch(),
            ),
            IconButton(
              icon: const Icon(Icons.cameraswitch_rounded),
              onPressed: () => _controller!.switchCamera(),
            ),
          ],
        ],
      ),
      body: Stack(
        children: [
          // Camera View
          if (_controller != null)
            MobileScanner(
              controller: _controller!,
              onDetect: _onDetect,
            )
          else
            // Fallback for platforms without camera
            Container(
              color: Colors.black,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.qr_code_scanner_rounded,
                      size: 80,
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Camera not available',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Use manual entry below',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Scan overlay
          CustomPaint(
            painter: _ScannerOverlayPainter(),
            child: const SizedBox.expand(),
          ),

          // Instructions
          Positioned(
            top: 40,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                ),
                child: const Text(
                  'Align QR code within the frame',
                  style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ),

          // Manual entry
          Positioned(
            bottom: 48,
            left: 24,
            right: 24,
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: AppButton(
                    text: 'Enter Code Manually',
                    onPressed: _showManualEntry,
                    variant: ButtonVariant.secondary,
                  ),
                ),
              ],
            ),
          ),

          // Loading overlay
          if (_isProcessing)
            Container(
              color: Colors.black.withValues(alpha: 0.7),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: AppTheme.primary),
                    SizedBox(height: 16),
                    Text(
                      'Processing...',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _onDetect(BarcodeCapture capture) {
    if (_hasScanned || _isProcessing) return;

    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null) return;

    _hasScanned = true;
    _handleQRCode(barcode!.rawValue!);
  }

  void _showManualEntry() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enter Event Code'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'e.g. umattend:event:abc123',
          ),
          autofocus: true,
          onSubmitted: (value) {
            Navigator.pop(context);
            _handleQRCode(value);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _handleQRCode(controller.text);
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleQRCode(String qrData) async {
    if (qrData.trim().isEmpty) return;

    // Validate QR code format
    final trimmed = qrData.trim();
    if (!trimmed.startsWith('umattend:event:')) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invalid QR code. Please scan a valid UMAttend event code.'),
            backgroundColor: AppTheme.destructive,
          ),
        );
      }
      setState(() => _hasScanned = false);
      return;
    }

    final eventId = trimmed.replaceFirst('umattend:event:', '');
    if (eventId.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invalid event code. The QR code appears to be malformed.'),
            backgroundColor: AppTheme.destructive,
          ),
        );
      }
      setState(() => _hasScanned = false);
      return;
    }

    setState(() => _isProcessing = true);

    // Try check-in
    final repo = ref.read(eventRepositoryProvider);
    final result = await repo.checkIn(eventId);

    if (mounted) {
      setState(() {
        _isProcessing = false;
        _hasScanned = false;
      });

      result.fold(
        (failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(failure.message),
              backgroundColor: AppTheme.destructive,
            ),
          );
        },
        (record) {
          _showSuccessDialog();
        },
      );
    }
  }


  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle_rounded, color: AppTheme.success, size: 56),
        title: const Text('Check-in Successful!'),
        content: const Text('Your attendance has been recorded.'),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.success,
              foregroundColor: Colors.white,
            ),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }
}

class _ScannerOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final overlayPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;

    final scanArea = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2 - 40),
      width: 260,
      height: 260,
    );

    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height)),
        Path()
          ..addRRect(RRect.fromRectAndRadius(scanArea, const Radius.circular(16)))
          ..close(),
      ),
      overlayPaint,
    );

    // Corner brackets
    final cornerPaint = Paint()
      ..color = AppTheme.primary
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const len = 35.0;

    // Top-left
    canvas.drawLine(scanArea.topLeft, scanArea.topLeft + const Offset(len, 0), cornerPaint);
    canvas.drawLine(scanArea.topLeft, scanArea.topLeft + const Offset(0, len), cornerPaint);
    // Top-right
    canvas.drawLine(scanArea.topRight, scanArea.topRight + const Offset(-len, 0), cornerPaint);
    canvas.drawLine(scanArea.topRight, scanArea.topRight + const Offset(0, len), cornerPaint);
    // Bottom-left
    canvas.drawLine(scanArea.bottomLeft, scanArea.bottomLeft + const Offset(len, 0), cornerPaint);
    canvas.drawLine(scanArea.bottomLeft, scanArea.bottomLeft + const Offset(0, -len), cornerPaint);
    // Bottom-right
    canvas.drawLine(scanArea.bottomRight, scanArea.bottomRight + const Offset(-len, 0), cornerPaint);
    canvas.drawLine(scanArea.bottomRight, scanArea.bottomRight + const Offset(0, -len), cornerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../providers/check_in_provider.dart';

/// Camera scanner for the QR code at the club entrance.
/// On a laptop: Android Emulator with "Webcam0" camera, or Chrome.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  /// Protects from handling the same QR code several times in a row.
  bool _handled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled || capture.barcodes.isEmpty) return;
    final code = capture.barcodes.first.rawValue;
    if (code == null) return;
    _handle(code);
  }

  Future<void> _handle(String code) async {
    _handled = true;
    final provider = context.read<CheckInProvider>();
    final success = await provider.checkIn(code);
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    if (success) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Welcome! Your locker: №${provider.lockerNumber}'),
        ),
      );
      context.pop();
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text(provider.error ?? 'Check-in failed')),
      );
      provider.clearError();
      // Let the user scan again.
      _handled = false;
    }
  }

  /// Fallback if there is no camera: type the code from the QR poster.
  Future<void> _enterManually() async {
    final textController = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Enter code'),
        content: TextField(
          controller: textController,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            hintText: 'FLEXAPP-CHECKIN-CLUB1',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, textController.text),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    textController.dispose();
    if (!mounted) return;
    if (code != null && code.isNotEmpty && !_handled) {
      await _handle(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<CheckInProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan QR at the entrance'),
        actions: [
          IconButton(
            tooltip: 'Switch camera',
            icon: const Icon(Icons.cameraswitch_outlined),
            onPressed: () => _controller.switchCamera(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 3),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          if (isLoading)
            const ColoredBox(
              color: Colors.black54,
              child: Center(child: CircularProgressIndicator()),
            ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Point the camera at the QR code at the reception',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      shadows: [Shadow(blurRadius: 6)],
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white70),
                    ),
                    onPressed: isLoading ? null : _enterManually,
                    icon: const Icon(Icons.keyboard),
                    label: const Text('Enter code manually'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

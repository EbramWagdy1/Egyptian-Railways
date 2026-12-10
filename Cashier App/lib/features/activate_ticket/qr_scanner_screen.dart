import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  bool _hasScanned = false;

  void _onDetect(BarcodeCapture capture) {
    if (_hasScanned) return;
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue?.trim();
      if (value == null || value.isEmpty) continue;
      _hasScanned = true;
      Navigator.of(context).pop(value);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navyDark,
      appBar: AppBar(
        title: const Text('مسح رمز QR', style: AppFonts.sectionTitle),
        backgroundColor: AppColors.white,
      ),
      body: MobileScanner(
        onDetect: _onDetect,
        errorBuilder: (context, error) {
          final message =
              error.errorCode == MobileScannerErrorCode.permissionDenied
                  ? 'اسمح للتطبيق باستخدام الكاميرا لمسح رمز QR'
                  : 'تعذر تشغيل الكاميرا: ${error.errorCode.name}';
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                message,
                style: AppFonts.bodyBold.copyWith(color: AppColors.white),
                textAlign: TextAlign.center,
              ),
            ),
          );
        },
      ),
    );
  }
}

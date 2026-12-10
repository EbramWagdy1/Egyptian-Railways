import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../theme/app_colors.dart';

class TicketQrCode extends StatelessWidget {
  final String? data;
  final double size;

  const TicketQrCode({
    super.key,
    required this.data,
    this.size = 144,
  });

  @override
  Widget build(BuildContext context) {
    if (data == null || data!.isEmpty) return const SizedBox.shrink();

    return QrImageView(
      data: data!,
      size: size,
      backgroundColor: AppColors.white,
      eyeStyle: const QrEyeStyle(
        eyeShape: QrEyeShape.square,
        color: AppColors.navyDark,
      ),
      dataModuleStyle: const QrDataModuleStyle(
        dataModuleShape: QrDataModuleShape.square,
        color: AppColors.navyDark,
      ),
    );
  }
}

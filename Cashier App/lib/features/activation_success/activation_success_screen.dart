import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/ticket_qr_code.dart';
import '../home/home_screen.dart';
import 'activation_success_widgets.dart';

class ActivationSuccessScreen extends StatelessWidget {
  final Map<String, dynamic>? activationResult;
  final List<String> qrTokens;
  final bool returnToPreviousOnScanAnother;
  const ActivationSuccessScreen({
    super.key,
    this.activationResult,
    this.qrTokens = const [],
    this.returnToPreviousOnScanAnother = true,
  });

  @override
  Widget build(BuildContext context) {
    final ticket = activationResult?['ticket'] is Map
        ? Map<String, dynamic>.from(activationResult!['ticket'] as Map)
        : null;
    final route =
        '${ticket?['trainNumber']?.toString() ?? ''} · ${ticket?['fromStation']?.toString() ?? ''} ← ${ticket?['toStation']?.toString() ?? ''}';
    final coachSeat =
        '${ticket?['carriageNumber']?.toString() ?? ''} · ${ticket?['seatNumber']?.toString() ?? ''}';
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                width: 84,
                height: 84,
                decoration: const BoxDecoration(
                  color: AppColors.successBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: AppColors.successGreen,
                  size: 40,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                AppStrings.ticketActivatedSuccess,
                style: AppFonts.displayTitle,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              const Text(
                'تم تفعيل التذكرة',
                style: AppFonts.subtitle,
              ),
              const SizedBox(height: 22),
              ActivatedTicketSummaryCard(
                routeText: route,
                coachSeatText: coachSeat,
              ),
              if (qrTokens.isNotEmpty) ...[
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final token in qrTokens)
                      TicketQrCode(data: token, size: 80),
                  ],
                ),
              ],
              const Spacer(),
              PrimaryActionButton(
                label: AppStrings.scanAnotherTicket,
                icon: Icons.camera_alt_outlined,
                onPressed: () {
                  if (returnToPreviousOnScanAnother) {
                    Navigator.pop(context, true);
                    return;
                  }
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const HomeScreen(),
                    ),
                    (_) => false,
                  );
                },
              ),
              const SizedBox(height: 10),
              SecondaryActionButton(
                label: AppStrings.backToHome,
                icon: Icons.home_outlined,
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                    (_) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/common_widgets.dart';
import '../activation_success/activation_success_widgets.dart';
import '../home/home_screen.dart';
import 'activation_error_widgets.dart';

class ActivationErrorScreen extends StatelessWidget {
  final Map<String, dynamic>? scanResult;
  const ActivationErrorScreen({super.key, this.scanResult});

  @override
  Widget build(BuildContext context) {
    final ticket = scanResult?['ticket'] is Map
        ? Map<String, dynamic>.from(scanResult!['ticket'] as Map)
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
            children: [
              const Spacer(),
              Container(
                width: 84,
                height: 84,
                decoration: const BoxDecoration(
                  color: AppColors.errorBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close,
                  color: AppColors.primaryRed,
                  size: 40,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                AppStrings.ticketAlreadyActivated,
                style: AppFonts.displayTitle,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              const Text(
                'تم تفعيل هذه التذكرة مسبقًا',
                style: AppFonts.subtitle,
              ),
              const SizedBox(height: 22),
              ActivatedTicketSummaryCard(
                routeText: route,
                coachSeatText: coachSeat,
              ),
              const SizedBox(height: 12),
              const SupervisorWarningBanner(),
              const Spacer(),
              PrimaryActionButton(
                label: AppStrings.scanAnotherTicket,
                icon: Icons.camera_alt_outlined,
                onPressed: () => Navigator.pop(context, true),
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

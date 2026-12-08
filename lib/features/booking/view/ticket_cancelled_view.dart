import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/utils/app_assets.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/core/widgets/custom_circle_icon_button.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:egyptianrailways/features/booking/view/widgets/cancelled_ticket_status_card.dart';
import 'package:egyptianrailways/features/booking/view/widgets/fine_due_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class TicketCancelledView extends StatelessWidget {
  const TicketCancelledView({
    super.key,
    required this.ticket,
  });

  final TicketDetailsModel ticket;

  String _localizedReason(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return '';
    switch (trimmed.toLowerCase()) {
      case 'userrequested':
        return 'تم الإلغاء بناءً على طلبك';
      case 'notactivatedintime':
        return AppStrings.autoCancelledReason(ticket.activationDeadline);
      case 'admin':
        return 'تم الإلغاء من قِبل الإدارة';
      default:
        return trimmed;
    }
  }

  @override
  Widget build(BuildContext context) {
    final lowerStatus = ticket.rawStatus.trim().toLowerCase();
    final isAutoCancelled = lowerStatus.contains('autocancel') ||
        lowerStatus.contains('expired') ||
        (ticket.fineAmount != null && ticket.fineAmount! > 0);
    final reasonText = _localizedReason(ticket.cancellationReason);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    CustomCircleIconButton(
                      assetPath: AppAssets.iconBack,
                      backgroundColor: AppColors.sky,
                      iconColor: AppColors.ink,
                      onTap: () => context.pop(),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      AppStrings.ticketStatus,
                      style: AppTextStyle.h3,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 82,
                          height: 82,
                          decoration: const BoxDecoration(
                            color: AppColors.errorBg,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 38,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isAutoCancelled
                            ? AppStrings.autoCancelledTitle
                            : AppStrings.ticketCancelledTitle,
                        textAlign: TextAlign.center,
                        style: AppTextStyle.h2,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        reasonText.isNotEmpty
                            ? reasonText
                            : isAutoCancelled
                                ? AppStrings.autoCancelledReason(
                                    ticket.activationDeadline,
                                  )
                                : AppStrings.ticketCancelledSuccess,
                        textAlign: TextAlign.center,
                        style: AppTextStyle.small,
                      ),
                      const SizedBox(height: 18),
                      CancelledTicketStatusCard(ticket: ticket),
                      if (isAutoCancelled) ...[
                        const SizedBox(height: 12),
                        const FineDueCard(),
                      ],
                      if (ticket.seatReleased) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.sky,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            AppStrings.seatReleased,
                            style: AppTextStyle.small.copyWith(
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CustomButton(
                      text: AppStrings.bookNewTicket,
                      height: 50,
                      onPressed: () => context.go(AppRoutes.home),
                    ),
                    const SizedBox(height: 10),
                    CustomButton(
                      text: AppStrings.backToHome,
                      height: 50,
                      backgroundColor: AppColors.sky,
                      textColor: AppColors.ink,
                      onPressed: () => context.go(AppRoutes.home),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

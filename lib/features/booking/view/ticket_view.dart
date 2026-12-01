import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/utils/app_assets.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_circle_icon_button.dart';
import 'package:egyptianrailways/features/booking/data/booking_dummy_data.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:egyptianrailways/features/booking/view/widgets/ticket_actions_grid.dart';
import 'package:egyptianrailways/features/booking/view/widgets/ticket_passenger_info_card.dart';
import 'package:egyptianrailways/features/booking/view/widgets/ticket_qr_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

class TicketView extends StatelessWidget {
  const TicketView({
    super.key,
    this.ticket = BookingDummyData.sampleTicket,
  });

  final TicketDetailsModel ticket;

  Future<void> _shareTicket(BuildContext context) async {
    final summary =
        '${AppStrings.train} ${ticket.trainNumber} · '
        '${ticket.fromStation} ← ${ticket.toStation} · '
        '${ticket.departureTime} ← ${ticket.arrivalTime} · '
        '${AppStrings.carAndSeat(ticket.carNumber, ticket.seatNumber)} · '
        '${AppStrings.bookingNumber}: ${ticket.bookingNumber}';
    await Clipboard.setData(ClipboardData(text: summary));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.ticketDetailsCopied)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final badgeBg =
        ticket.isActivated ? AppColors.successBg : AppColors.warningBg;
    final badgeColor =
        ticket.isActivated ? AppColors.success : AppColors.warningText;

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
                      AppStrings.yourTicket,
                      style: AppTextStyle.h3,
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        ticket.statusLabel,
                        style: AppTextStyle.badge.copyWith(color: badgeColor),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TicketQrCard(ticket: ticket),
                      const SizedBox(height: 12),
                      TicketPassengerInfoCard(ticket: ticket),
                      const SizedBox(height: 12),
                      TicketActionsGrid(
                        onSaveTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(AppStrings.ticketSavedToPhone),
                            ),
                          );
                        },
                        onShareTap: () => _shareTicket(context),
                        onEditTap: () => context.pop(),
                        onCancelTap: () => context.push(
                          AppRoutes.cancelTicket,
                          extra: ticket,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        AppStrings.activateBeforeNote(
                          ticket.activationDeadline,
                        ),
                        textAlign: TextAlign.center,
                        style: AppTextStyle.small,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

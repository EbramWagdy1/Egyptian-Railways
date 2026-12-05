import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/services/service_locator.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/features/booking/data/offline_tickets_storage.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:egyptianrailways/features/booking/view/widgets/booking_confirmed_ticket_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class BookingConfirmedView extends StatelessWidget {
  const BookingConfirmedView({
    super.key,
    required this.tickets,
  });

  final List<TicketDetailsModel> tickets;

  Future<void> _saveTickets(BuildContext context) async {
    await getIt<OfflineTicketsStorage>().saveTickets(tickets);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            tickets.length > 1
                ? AppStrings.ticketsSavedToPhone
                : AppStrings.ticketSavedToPhone,
          ),
          backgroundColor: AppColors.success,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final primaryTicket = tickets.first;
    final hasReturn = tickets.length > 1;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 28, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 76,
                          height: 76,
                          decoration: const BoxDecoration(
                            color: AppColors.successBg,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: const BoxDecoration(
                              color: AppColors.success,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 28,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        AppStrings.bookingConfirmed,
                        textAlign: TextAlign.center,
                        style: AppTextStyle.h2,
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        AppStrings.beAtStationBefore,
                        textAlign: TextAlign.center,
                        style: AppTextStyle.small,
                      ),
                      const SizedBox(height: 20),
                      for (int i = 0; i < tickets.length; i++) ...[
                        if (hasReturn) ...[
                          Text(
                            i == 0
                                ? AppStrings.outboundTicketLabel
                                : AppStrings.returnTicketLabel,
                            style: AppTextStyle.captionBold.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 6),
                        ],
                        GestureDetector(
                          onTap: () => context.push(
                            AppRoutes.ticket,
                            extra: TicketViewArgs(
                              ticket: tickets[i],
                              ticketId: tickets[i].ticketId,
                            ),
                          ),
                          child: BookingConfirmedTicketCard(ticket: tickets[i]),
                        ),
                        if (i < tickets.length - 1) const SizedBox(height: 14),
                      ],
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warningBg,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          AppStrings.activationDeadlineNote(
                            primaryTicket.activationDeadline,
                          ),
                          textAlign: TextAlign.center,
                          style: AppTextStyle.smallSemiBold.copyWith(
                            color: AppColors.warningTextStrong,
                            height: 1.5,
                          ),
                        ),
                      ),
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
                      text: AppStrings.viewTicket,
                      height: 50,
                      onPressed: () {
                        context.push(
                          AppRoutes.ticket,
                          extra: TicketViewArgs(
                            ticket: primaryTicket,
                            ticketId: primaryTicket.ticketId,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    CustomButton(
                      text: hasReturn
                          ? AppStrings.saveTicketsOnPhone
                          : AppStrings.saveOnPhone,
                      height: 50,
                      backgroundColor: AppColors.sky,
                      textColor: AppColors.ink,
                      onPressed: () => _saveTickets(context),
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: GestureDetector(
                        onTap: () => context.go(AppRoutes.home),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            AppStrings.backToHome,
                            style: AppTextStyle.bodySemiBold.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ),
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

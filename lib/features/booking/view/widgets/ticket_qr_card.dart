import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class TicketQrCard extends StatelessWidget {
  const TicketQrCard({
    super.key,
    required this.ticket,
  });

  final TicketDetailsModel ticket;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        ticket.departureTime,
                        style: AppTextStyle.h2.copyWith(
                          color: AppColors.textOnDark,
                        ),
                      ),
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 12),
                          height: 2,
                          color: AppColors.darkCardTrack,
                        ),
                      ),
                      Text(
                        ticket.arrivalTime,
                        style: AppTextStyle.h2.copyWith(
                          color: AppColors.textOnDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        ticket.fromStation,
                        style: AppTextStyle.caption.copyWith(
                          color: AppColors.textOnDarkMuted,
                        ),
                      ),
                      Text(
                        ticket.toStation,
                        style: AppTextStyle.caption.copyWith(
                          color: AppColors.textOnDarkMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 16,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18),
                    child: Divider(
                      height: 1,
                      thickness: 1.5,
                      color: AppColors.darkCardTrack,
                    ),
                  ),
                  Positioned(
                    left: -8,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: AppColors.background,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Positioned(
                    right: -8,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: AppColors.background,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Container(
                width: 156,
                height: 156,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: QrImageView(
                  data: ticket.ticketId.isNotEmpty
                      ? ticket.ticketId
                      : (ticket.qrToken.isNotEmpty
                          ? ticket.qrToken
                          : ticket.bookingNumber),
                  version: QrVersions.auto,
                  size: 132,
                  padding: EdgeInsets.zero,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: AppColors.ink,
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  Expanded(
                    child: _BottomDetailColumn(
                      label: AppStrings.train,
                      value: ticket.trainNumber,
                    ),
                  ),
                  Expanded(
                    child: _BottomDetailColumn(
                      label: AppStrings.car,
                      value: ticket.carNumber,
                    ),
                  ),
                  Expanded(
                    child: _BottomDetailColumn(
                      label: AppStrings.seat,
                      value: ticket.seatNumber,
                    ),
                  ),
                  Expanded(
                    child: _BottomDetailColumn(
                      label: AppStrings.platform,
                      value: ticket.platform,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomDetailColumn extends StatelessWidget {
  const _BottomDetailColumn({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTextStyle.caption.copyWith(
            color: AppColors.textOnDarkMuted,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyle.bodyBold.copyWith(
            fontSize: 16,
            color: AppColors.textOnDark,
          ),
        ),
      ],
    );
  }
}

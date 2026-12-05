import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:egyptianrailways/features/seat_selection/model/seat_selection_model.dart';
import 'package:flutter/material.dart';

Future<bool?> showBookingTermsSheet(
  BuildContext context, {
  required String departureTime,
  BookingTermsModel terms = const BookingTermsModel(),
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.ink.withValues(alpha: 0.45),
    builder: (sheetContext) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: BookingTermsBottomSheet(
          departureTime: departureTime,
          terms: terms,
        ),
      );
    },
  );
}

class BookingTermsBottomSheet extends StatefulWidget {
  const BookingTermsBottomSheet({
    super.key,
    required this.departureTime,
    this.terms = const BookingTermsModel(),
  });

  final String departureTime;
  final BookingTermsModel terms;

  @override
  State<BookingTermsBottomSheet> createState() =>
      _BookingTermsBottomSheetState();
}

class _BookingTermsBottomSheetState extends State<BookingTermsBottomSheet> {
  bool _agreed = true;

  @override
  Widget build(BuildContext context) {
    final depTime =
        widget.departureTime.isEmpty ? '07:05' : widget.departureTime;
    final arriveTime = TicketDetailsModel.computeTimeOffset(
      depTime,
      -widget.terms.arriveAtStationMinutesBefore,
      fallback: '06:05',
    );
    final deadlineTime = TicketDetailsModel.computeTimeOffset(
      depTime,
      -widget.terms.activationCutoffMinutesBefore,
      fallback: '06:35',
    );
    final finePercent = widget.terms.finePercentOfTicket;
    final fineLabel = finePercent == 12.5
        ? 'ثمن التذكرة (1/8 · 12.5%)'
        : '${finePercent.toStringAsFixed(finePercent % 1 == 0 ? 0 : 1)}% من قيمة التذكرة';

    return Material(
      color: AppColors.card,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.line,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: Container(
                  width: 58,
                  height: 58,
                  decoration: const BoxDecoration(
                    color: AppColors.warningBg,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.access_time_rounded,
                    size: 28,
                    color: AppColors.warningText,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                AppStrings.activationTitle,
                textAlign: TextAlign.center,
                style: AppTextStyle.h3,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppColors.sky,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _TimeSummaryItem(
                        time: arriveTime,
                        label: AppStrings.arriveAtStation,
                      ),
                    ),
                    Expanded(
                      child: _TimeSummaryItem(
                        time: deadlineTime,
                        label: AppStrings.activationDeadline,
                        isHighlighted: true,
                      ),
                    ),
                    Expanded(
                      child: _TimeSummaryItem(
                        time: depTime,
                        label: AppStrings.departureTime,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const _NumberedRuleRow(
                number: '1',
                text: AppStrings.activationRule1,
              ),
              const SizedBox(height: 10),
              const _NumberedRuleRow(
                number: '2',
                text: AppStrings.activationRule2,
              ),
              const SizedBox(height: 10),
              const _NumberedRuleRow(
                number: '3',
                text: AppStrings.activationRule3,
                isWarning: true,
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.errorBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'في حالة عدم التفعيل: هتتحسب عليك غرامة بقيمة $fineLabel، وبتتدفع مع تذكرتك الجاية في الشباك.',
                      style: AppTextStyle.smallSemiBold.copyWith(
                        color: AppColors.errorText,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Divider(height: 1, color: Color(0xFFF3C6C6)),
                    const SizedBox(height: 8),
                    Text(
                      'غرامات إلغاء / إرجاع التذاكر:',
                      style: AppTextStyle.captionBold.copyWith(
                        color: AppColors.errorText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '• قبل السفر بـ 48 ساعة: خصم 25% من قيمة التذكرة.\n'
                      '• قبل السفر بـ 24 ساعة: خصم 50% من قيمة التذكرة.',
                      style: AppTextStyle.caption.copyWith(
                        color: AppColors.errorText,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: () {
                  setState(() {
                    _agreed = !_agreed;
                  });
                },
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: _agreed ? AppColors.primary : AppColors.card,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: _agreed ? AppColors.primary : AppColors.line,
                            width: 1.5,
                          ),
                        ),
                        child: _agreed
                            ? const Icon(
                                Icons.check_rounded,
                                size: 16,
                                color: Colors.white,
                              )
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        AppStrings.understoodAndAgree,
                        style: AppTextStyle.smallSemiBold.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              CustomButton(
                text: AppStrings.agreeAndContinue,
                height: 50,
                borderRadius: 14,
                onPressed: _agreed
                    ? () => Navigator.of(context).pop(true)
                    : null,
              ),
              const SizedBox(height: 10),
              CustomButton(
                text: AppStrings.back,
                height: 50,
                borderRadius: 14,
                backgroundColor: AppColors.sky,
                textColor: AppColors.ink,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeSummaryItem extends StatelessWidget {
  const _TimeSummaryItem({
    required this.time,
    required this.label,
    this.isHighlighted = false,
  });

  final String time;
  final String label;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          time,
          style: AppTextStyle.h4.copyWith(
            fontSize: 19,
            color: isHighlighted ? AppColors.primary : AppColors.ink,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyle.micro,
        ),
      ],
    );
  }
}

class _NumberedRuleRow extends StatelessWidget {
  const _NumberedRuleRow({
    required this.number,
    required this.text,
    this.isWarning = false,
  });

  final String number;
  final String text;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: isWarning ? AppColors.primary : AppColors.ink,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            number,
            style: AppTextStyle.captionBold.copyWith(
              color: Colors.white,
              fontSize: 11,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: AppTextStyle.small.copyWith(
              color: AppColors.ink,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:flutter/material.dart';

class SavedPassengerPickerResult {
  const SavedPassengerPickerResult({
    this.selectedPassenger,
    this.addNew = false,
  });

  final PassengerModel? selectedPassenger;
  final bool addNew;
}

Future<SavedPassengerPickerResult?> showSavedPassengersPickerSheet(
  BuildContext context, {
  required List<PassengerModel> passengers,
  required PassengerModel selectedPassenger,
}) {
  return showModalBottomSheet<SavedPassengerPickerResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  const SizedBox(height: 14),
                  const Text(
                    AppStrings.savedPassengers,
                    style: AppTextStyle.h4,
                  ),
                  const SizedBox(height: 10),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(sheetContext).size.height * 0.4,
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: passengers.length,
                      separatorBuilder: (_, _) => const Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColors.line,
                      ),
                      itemBuilder: (context, index) {
                        final item = passengers[index];
                        final isSelected =
                            item.fullName == selectedPassenger.fullName &&
                                item.nationalId == selectedPassenger.nationalId;
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            item.fullName,
                            style: isSelected
                                ? AppTextStyle.bodyBold.copyWith(
                                    color: AppColors.primary,
                                  )
                                : AppTextStyle.bodySemiBold,
                          ),
                          subtitle: Text(
                            '${item.relationship} · ${item.ticketType}',
                            style: AppTextStyle.caption,
                          ),
                          trailing: isSelected
                              ? const Icon(
                                  Icons.check_rounded,
                                  color: AppColors.primary,
                                )
                              : null,
                          onTap: () {
                            Navigator.of(sheetContext).pop(
                              SavedPassengerPickerResult(
                                selectedPassenger: item,
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  CustomButton(
                    text: AppStrings.addNewPassenger,
                    height: 46,
                    backgroundColor: AppColors.sky,
                    textColor: AppColors.ink,
                    onPressed: () {
                      Navigator.of(sheetContext).pop(
                        const SavedPassengerPickerResult(addNew: true),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

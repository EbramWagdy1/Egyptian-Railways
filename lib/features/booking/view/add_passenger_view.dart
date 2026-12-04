import 'package:egyptianrailways/core/utils/app_assets.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/core/widgets/custom_circle_icon_button.dart';
import 'package:egyptianrailways/core/widgets/custom_picker_field.dart';
import 'package:egyptianrailways/core/widgets/custom_text_field.dart';
import 'package:egyptianrailways/features/booking/data/booking_dummy_data.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:egyptianrailways/features/booking/view/widgets/scan_id_camera_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

class AddPassengerView extends StatefulWidget {
  const AddPassengerView({
    super.key,
    this.initialPassenger,
  });

  final PassengerModel? initialPassenger;

  @override
  State<AddPassengerView> createState() => _AddPassengerViewState();
}

class _AddPassengerViewState extends State<AddPassengerView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _nationalIdController;
  late String _selectedTicketType;
  late String _selectedRelationship;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialPassenger?.fullName ?? '',
    );
    _nationalIdController = TextEditingController(
      text: widget.initialPassenger?.nationalId ?? '',
    );
    _selectedTicketType = widget.initialPassenger?.ticketType ??
        BookingDummyData.ticketTypes.first;
    _selectedRelationship = widget.initialPassenger?.relationship ??
        BookingDummyData.relationships.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nationalIdController.dispose();
    super.dispose();
  }

  Future<void> _pickOption({
    required String title,
    required List<String> options,
    required String currentValue,
    required ValueChanged<String> onSelected,
  }) async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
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
                    Text(title, style: AppTextStyle.h4),
                    const SizedBox(height: 10),
                    for (final option in options)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          option,
                          style: option == currentValue
                              ? AppTextStyle.bodyBold.copyWith(
                                  color: AppColors.primary,
                                )
                              : AppTextStyle.body,
                        ),
                        trailing: option == currentValue
                            ? const Icon(
                                Icons.check_rounded,
                                color: AppColors.primary,
                              )
                            : null,
                        onTap: () => Navigator.of(sheetContext).pop(option),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    if (chosen != null && mounted) {
      onSelected(chosen);
    }
  }

  void _savePassenger() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.pop(
      PassengerModel(
        fullName: _nameController.text.trim(),
        nationalId: _nationalIdController.text.trim(),
        ticketType: _selectedTicketType,
        relationship: _selectedRelationship,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                      AppStrings.addPassenger,
                      style: AppTextStyle.h3,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ScanIdCameraButton(
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(AppStrings.cameraScanSoon),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          AppStrings.orEnterManually,
                          textAlign: TextAlign.center,
                          style: AppTextStyle.caption,
                        ),
                        const SizedBox(height: 14),
                        CustomTextField(
                          label: AppStrings.fullName,
                          hintText: AppStrings.passengerNameHint,
                          controller: _nameController,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return AppStrings.enterPassengerName;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        CustomTextField(
                          label: AppStrings.nationalId,
                          hintText: AppStrings.nationalIdHint,
                          controller: _nationalIdController,
                          keyboardType: TextInputType.number,
                          maxLength: 14,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                        ),
                        const SizedBox(height: 14),
                        CustomPickerField(
                          label: AppStrings.ticketType,
                          value: _selectedTicketType,
                          onTap: () => _pickOption(
                            title: AppStrings.ticketType,
                            options: BookingDummyData.ticketTypes,
                            currentValue: _selectedTicketType,
                            onSelected: (val) {
                              setState(() {
                                _selectedTicketType = val;
                              });
                            },
                          ),
                        ),
                        const SizedBox(height: 14),
                        CustomPickerField(
                          label: AppStrings.relationship,
                          value: _selectedRelationship,
                          onTap: () => _pickOption(
                            title: AppStrings.relationship,
                            options: BookingDummyData.relationships,
                            currentValue: _selectedRelationship,
                            onSelected: (val) {
                              setState(() {
                                _selectedRelationship = val;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: CustomButton(
                  text: AppStrings.savePassenger,
                  height: 50,
                  onPressed: _savePassenger,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

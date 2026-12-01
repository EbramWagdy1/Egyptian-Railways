import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';

class PassengerFormFields extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController nationalIdController;
  final TextEditingController ticketTypeController;
  final TextEditingController relationController;

  const PassengerFormFields({
    super.key,
    required this.nameController,
    required this.nationalIdController,
    required this.ticketTypeController,
    required this.relationController,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildLabel(AppStrings.namepassenger),
          _buildField(controller: nameController, hint:AppStrings.namepassenger ),
          const SizedBox(height: 16),

          _buildLabel(AppStrings.nationalId),
          _buildField(
            controller: nationalIdController,
            hint: AppStrings.countnums,
            keyboardType: TextInputType.number,
            maxLength: 14,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: 16),

          _buildLabel(AppStrings.typeTicket),
          _buildField(controller: ticketTypeController, hint: AppStrings.normal),
          const SizedBox(height: 16),

          _buildLabel(AppStrings.typeRelationship),
          _buildField(controller: relationController, hint: AppStrings.famOrFre),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          fontFamily: 'Cairo',
          color: AppColors.textMuted,
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
    int? maxLength,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLength: maxLength,
        inputFormatters: inputFormatters,
        textAlignVertical: TextAlignVertical.center,
        style: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 14,
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          counterText: '',
          hintText: hint,
          hintStyle: const TextStyle(
            fontSize: 13,
            fontFamily: 'Cairo',
            color: AppColors.textHint,
          ),
          filled: true,
          fillColor: AppColors.card,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.line, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.line, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.ink, width: 1),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.error, width: 1),
          ),
        ),
      ),
    );
  }
}

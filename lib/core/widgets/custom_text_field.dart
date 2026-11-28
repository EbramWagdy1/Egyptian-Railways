import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:flutter/material.dart';

class CustomTextField extends StatefulWidget {
  const CustomTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.isPassword = false,
    this.isLtr = false,
    this.onTap,
    this.readOnly = false,
    this.trailing,
    this.controller,
    this.validator,
  });

  final String label;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool isPassword;

  /// Email, phone, ID and passport values are typed left-to-right.
  final bool isLtr;
  final VoidCallback? onTap;
  final bool readOnly;
  final Widget? trailing;
  final TextEditingController? controller;
  final String? Function(String?)? validator;

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obscure = true;

  OutlineInputBorder get _border => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: AppColors.line),
  );

  @override
  Widget build(BuildContext context) {
    Widget? suffix = widget.trailing;
    if (widget.isPassword) {
      suffix = IconButton(
        onPressed: () => setState(() => _obscure = !_obscure),
        icon: Icon(
          _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          size: 20,
          color: AppColors.textMuted,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: AppTextStyle.label),
        const SizedBox(height: 6),
        TextFormField(
          controller: widget.controller,
          validator: widget.validator,
          //autovalidateMode: AutovalidateMode.onUserInteraction,
          obscureText: widget.isPassword && _obscure,
          keyboardType: widget.keyboardType,
          readOnly: widget.readOnly,
          onTap: widget.onTap,
          textDirection: widget.isLtr ? TextDirection.ltr : null,
          textAlign: widget.isLtr ? TextAlign.right : TextAlign.start,
          style: AppTextStyle.body,
          cursorColor: AppColors.primary,
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: AppTextStyle.hint,
            filled: true,
            fillColor: AppColors.card,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 16,
            ),
            prefixIcon: Icon(widget.icon, size: 20, color: AppColors.textMuted),
            suffixIcon: suffix,
            enabledBorder: _border,
            border: _border,
            focusedBorder: _border.copyWith(
              borderSide: const BorderSide(color: AppColors.ink, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

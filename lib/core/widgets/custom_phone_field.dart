import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomPhoneField extends StatefulWidget {
  const CustomPhoneField({
    super.key,
    this.label,
    required this.controller,
    required this.flag,
    required this.dialCode,
    this.hintText,
    this.maxLength,
    this.onCountryTap,
    this.validator,
  });

  final String? label;
  final TextEditingController controller;
  final String flag;
  final String dialCode;
  final String? hintText;
  final int? maxLength;
  final VoidCallback? onCountryTap;
  final String? Function(String?)? validator;

  @override
  State<CustomPhoneField> createState() => _CustomPhoneFieldState();
}

class _CustomPhoneFieldState extends State<CustomPhoneField> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted) {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      initialValue: widget.controller.text,
      validator: (_) => widget.validator?.call(widget.controller.text),
      builder: (fieldState) {
        final borderColor = fieldState.hasError
            ? AppColors.error
            : _isFocused
                ? AppColors.ink
                : AppColors.line;

        final inputBox = Container(
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor),
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              children: [
                Material(
                  color: Colors.transparent,
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(14),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: widget.onCountryTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.flag,
                            style: const TextStyle(fontSize: 18),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            widget.dialCode,
                            style: AppTextStyle.bodySemiBold,
                          ),
                          if (widget.onCountryTap != null) ...[
                            const SizedBox(width: 2),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18,
                              color: AppColors.textMuted,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 1,
                  height: 24,
                  color: AppColors.line,
                ),
                Expanded(
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focusNode,
                    keyboardType: TextInputType.phone,
                    maxLength: widget.maxLength,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: AppTextStyle.body,
                    onChanged: fieldState.didChange,
                    decoration: InputDecoration(
                      hintText: widget.hintText,
                      hintStyle: AppTextStyle.hint,
                      counterText: '',
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.label != null) ...[
              Text(
                widget.label!,
                style: AppTextStyle.label,
              ),
              const SizedBox(height: 6),
            ],
            inputBox,
            if (fieldState.hasError) ...[
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  fieldState.errorText!,
                  style: AppTextStyle.caption.copyWith(color: AppColors.error),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

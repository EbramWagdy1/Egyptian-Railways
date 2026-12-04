import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OtpCodeFields extends StatefulWidget {
  const OtpCodeFields({
    super.key,
    this.length = 6,
    required this.onChanged,
    this.onCompleted,
    this.initialCode,
  });

  final int length;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onCompleted;
  final String? initialCode;

  @override
  State<OtpCodeFields> createState() => _OtpCodeFieldsState();
}

class _OtpCodeFieldsState extends State<OtpCodeFields> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;
  late final List<FocusNode> _keyFocusNodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      widget.length,
          (index) => TextEditingController(),
    );
    _focusNodes = List.generate(
      widget.length,
          (index) => FocusNode(),
    );
    _keyFocusNodes = List.generate(
      widget.length,
          (index) => FocusNode(),
    );

    if (widget.initialCode != null && widget.initialCode!.isNotEmpty) {
      for (int i = 0; i < widget.initialCode!.length && i < widget.length; i++) {
        _controllers[i].text = widget.initialCode![i];
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          final nextIndex = widget.initialCode!.length < widget.length
              ? widget.initialCode!.length
              : widget.length - 1;
          _focusNodes[nextIndex].requestFocus();
        }
      });
    }

    for (int i = 0; i < widget.length; i++) {
      _focusNodes[i].addListener(() {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    for (final node in _keyFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  String get _currentCode => _controllers.map((c) => c.text.trim()).join();

  void _onDigitChanged(String value, int index) {
    if (value.length > 1) {
      final clean = value.replaceAll(RegExp(r'\D'), '');
      for (int i = 0; i < clean.length && (index + i) < widget.length; i++) {
        _controllers[index + i].text = clean[i];
      }
      final nextIdx = (index + clean.length) < widget.length
          ? (index + clean.length)
          : widget.length - 1;
      _focusNodes[nextIdx].requestFocus();
    } else if (value.isNotEmpty) {
      if (index + 1 < widget.length) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    }

    final code = _currentCode;
    widget.onChanged(code);
    if (code.length == widget.length) {
      widget.onCompleted?.call(code);
    }
  }

  void _onKeyDown(KeyEvent event, int index) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace) {
      if (_controllers[index].text.isEmpty && index > 0) {
        _controllers[index - 1].clear();
        _focusNodes[index - 1].requestFocus();
        widget.onChanged(_currentCode);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        children: List.generate(widget.length, (index) {
          final isFocused = _focusNodes[index].hasFocus;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                left: index == 0 ? 0 : 4,
                right: index == widget.length - 1 ? 0 : 4,
              ),
              child: KeyboardListener(
                focusNode: _keyFocusNodes[index],
                onKeyEvent: (event) => _onKeyDown(event, index),
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isFocused ? AppColors.primary : AppColors.line,
                      width: isFocused ? 1.6 : 1.2,
                    ),
                  ),
                  child: Center(
                    child: TextField(
                      controller: _controllers[index],
                      focusNode: _focusNodes[index],
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      maxLength: 1,
                      style: const TextStyle(
                        fontFamily: AppTextStyle.cairo,
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                        color: AppColors.ink,
                      ),
                      decoration: const InputDecoration(
                        counterText: '',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: (val) => _onDigitChanged(val, index),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
import 'dart:async';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:flutter/material.dart';

class ResendTimerWidget extends StatefulWidget {
  const ResendTimerWidget({
    super.key,
    this.initialSeconds = 42,
    required this.onResend,
  });

  final int initialSeconds;
  final Future<void> Function() onResend;

  @override
  State<ResendTimerWidget> createState() => _ResendTimerWidgetState();
}

class _ResendTimerWidgetState extends State<ResendTimerWidget> {
  late int _remainingSeconds;
  Timer? _timer;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.initialSeconds;
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        if (mounted) {
          setState(() {
            _remainingSeconds--;
          });
        }
      } else {
        _timer?.cancel();
      }
    });
  }

  String get _formattedTime {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Future<void> _handleResend() async {
    if (_remainingSeconds > 0 || _isResending) return;
    setState(() {
      _isResending = true;
    });
    try {
      await widget.onResend();
      if (mounted) {
        setState(() {
          _remainingSeconds = widget.initialSeconds;
          _isResending = false;
        });
        _startTimer();
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isResending = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          AppStrings.resendAfter(_formattedTime),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: AppTextStyle.cairo,
            fontWeight: FontWeight.w400,
            fontSize: 13,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: _remainingSeconds == 0 ? _handleResend : null,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: Text(
            AppStrings.resendCode,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTextStyle.cairo,
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: _remainingSeconds == 0
                  ? AppColors.primary
                  : AppColors.textHint,
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:flutter/material.dart';

class ServerErrorView extends StatelessWidget {
  const ServerErrorView({
    super.key,
    required this.onRetry,
    this.title,
    this.message,
    this.onViewSavedTickets,
    this.isRetrying = false,
  });

  final VoidCallback onRetry;
  final String? title;
  final String? message;
  final VoidCallback? onViewSavedTickets;
  final bool isRetrying;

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
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 112,
                          height: 112,
                          decoration: const BoxDecoration(
                            color: AppColors.errorBg,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.cloud_off_rounded,
                            size: 46,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          title ?? AppStrings.serverErrorTitle,
                          textAlign: TextAlign.center,
                          style: AppTextStyle.h2,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          message ?? AppStrings.serverErrorBody,
                          textAlign: TextAlign.center,
                          style: AppTextStyle.small.copyWith(height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CustomButton(
                      text: AppStrings.retryConnection,
                      height: 50,
                      onPressed: isRetrying ? null : onRetry,
                    ),
                    if (onViewSavedTickets != null) ...[
                      const SizedBox(height: 10),
                      CustomButton(
                        text: AppStrings.viewSavedTickets,
                        height: 50,
                        backgroundColor: AppColors.sky,
                        textColor: AppColors.ink,
                        onPressed: onViewSavedTickets,
                      ),
                    ],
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

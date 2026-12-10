import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:flutter/material.dart';

enum AppSnackBarType {
  success,
  error,
  warning,
  info,
}

class AppSnackBar {
  AppSnackBar._();

  static void show(
    BuildContext context, {
    required String message,
    AppSnackBarType type = AppSnackBarType.info,
    Duration? duration,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    final config = _SnackBarStyleConfig.fromType(type);
    final effectiveDuration = duration ??
        (type == AppSnackBarType.error || type == AppSnackBarType.warning
            ? const Duration(seconds: 4)
            : const Duration(seconds: 3));

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          elevation: 0,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          padding: EdgeInsets.zero,
          duration: effectiveDuration,
          dismissDirection: DismissDirection.horizontal,
          content: _SnackBarCard(
            message: message,
            config: config,
            onDismiss: () => messenger.hideCurrentSnackBar(),
          ),
        ),
      );
  }

  static void success(BuildContext context, String message) => show(
        context,
        message: message,
        type: AppSnackBarType.success,
      );

  static void error(BuildContext context, String message) => show(
        context,
        message: message,
        type: AppSnackBarType.error,
      );

  static void warning(BuildContext context, String message) => show(
        context,
        message: message,
        type: AppSnackBarType.warning,
      );

  static void info(BuildContext context, String message) => show(
        context,
        message: message,
        type: AppSnackBarType.info,
      );
}

class _SnackBarStyleConfig {
  const _SnackBarStyleConfig({
    required this.icon,
    required this.accentColor,
    required this.badgeBackground,
    required this.borderColor,
  });

  final IconData icon;
  final Color accentColor;
  final Color badgeBackground;
  final Color borderColor;

  factory _SnackBarStyleConfig.fromType(AppSnackBarType type) {
    switch (type) {
      case AppSnackBarType.success:
        return _SnackBarStyleConfig(
          icon: Icons.check_circle_rounded,
          accentColor: AppColors.success,
          badgeBackground: AppColors.successBg,
          borderColor: AppColors.success.withValues(alpha: 0.35),
        );
      case AppSnackBarType.error:
        return _SnackBarStyleConfig(
          icon: Icons.error_outline_rounded,
          accentColor: AppColors.error,
          badgeBackground: AppColors.errorBg,
          borderColor: AppColors.error.withValues(alpha: 0.35),
        );
      case AppSnackBarType.warning:
        return _SnackBarStyleConfig(
          icon: Icons.warning_amber_rounded,
          accentColor: AppColors.warningTextStrong,
          badgeBackground: AppColors.warningBg,
          borderColor: AppColors.warning.withValues(alpha: 0.6),
        );
      case AppSnackBarType.info:
        return const _SnackBarStyleConfig(
          icon: Icons.info_outline_rounded,
          accentColor: AppColors.ink,
          badgeBackground: AppColors.sky,
          borderColor: AppColors.line,
        );
    }
  }
}

class _SnackBarCard extends StatelessWidget {
  const _SnackBarCard({
    required this.message,
    required this.config,
    required this.onDismiss,
  });

  final String message;
  final _SnackBarStyleConfig config;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 11, 8, 11),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: config.borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: config.badgeBackground,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              config.icon,
              size: 20,
              color: config.accentColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: AppTextStyle.smallSemiBold.copyWith(
                color: AppColors.ink,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: onDismiss,
            borderRadius: BorderRadius.circular(8),
            child: const Padding(
              padding: EdgeInsets.all(6),
              child: Icon(
                Icons.close_rounded,
                size: 18,
                color: AppColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

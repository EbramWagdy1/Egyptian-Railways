import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/features/live_tracking/model/live_tracking_model.dart';
import 'package:flutter/material.dart';

enum ShareTrainLocationChoice {
  continuous,
  once,
  manual,
  copySummary,
}

class ShareTrainLocationSheet extends StatelessWidget {
  const ShareTrainLocationSheet({
    super.key,
    required this.currentMode,
  });

  final LocationShareMode currentMode;

  static Future<ShareTrainLocationChoice?> show(
    BuildContext context, {
    required LocationShareMode currentMode,
  }) {
    return showModalBottomSheet<ShareTrainLocationChoice>(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ShareTrainLocationSheet(currentMode: currentMode),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isContinuousActive = currentMode == LocationShareMode.continuous;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.line,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'شارك مكان القطار',
                style: AppTextStyle.h3,
              ),
              const SizedBox(height: 4),
              Text(
                'تحب تشارك إزاي؟',
                style: AppTextStyle.caption.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 14),
              _ShareOptionCard(
                icon: isContinuousActive
                    ? Icons.stop_circle_outlined
                    : Icons.my_location_rounded,
                iconBgColor:
                    isContinuousActive ? AppColors.primary : AppColors.success,
                title: isContinuousActive
                    ? 'إيقاف التتبع التلقائي'
                    : 'رحلتي كاملة',
                badgeText: isContinuousActive ? 'شغّال الآن' : 'الأفضل',
                badgeColor:
                    isContinuousActive ? AppColors.primary : AppColors.success,
                subtitle: isContinuousActive
                    ? 'اضغط لإيقاف مشاركة الموقع تلقائياً'
                    : 'تلقائي لحد محطتك',
                onTap: () => Navigator.of(context)
                    .pop(ShareTrainLocationChoice.continuous),
              ),
              const SizedBox(height: 10),
              _ShareOptionCard(
                icon: Icons.near_me_rounded,
                iconBgColor: const Color(0xFF8E5CF5),
                title: 'مرة واحدة',
                subtitle: 'تحدث مكان القطار دلوقتي',
                onTap: () =>
                    Navigator.of(context).pop(ShareTrainLocationChoice.once),
              ),
              const SizedBox(height: 10),
              _ShareOptionCard(
                icon: Icons.edit_location_alt_rounded,
                iconBgColor: const Color(0xFFF59E0B),
                title: 'تبليغ يدوي',
                subtitle: 'من غير GPS — اختار المحطة',
                onTap: () =>
                    Navigator.of(context).pop(ShareTrainLocationChoice.manual),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => Navigator.of(context)
                    .pop(ShareTrainLocationChoice.copySummary),
                icon: const Icon(Icons.copy_rounded, size: 16),
                label: const Text('نسخ تفاصيل الرحلة للمشاركة'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShareOptionCard extends StatelessWidget {
  const _ShareOptionCard({
    required this.icon,
    required this.iconBgColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badgeText,
    this.badgeColor,
  });

  final IconData icon;
  final Color iconBgColor;
  final String title;
  final String subtitle;
  final String? badgeText;
  final Color? badgeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: AppTextStyle.bodyBold.copyWith(fontSize: 14),
                        ),
                        if (badgeText != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            badgeText!,
                            style: AppTextStyle.captionBold.copyWith(
                              color: badgeColor ?? AppColors.success,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTextStyle.caption.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_left_rounded,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

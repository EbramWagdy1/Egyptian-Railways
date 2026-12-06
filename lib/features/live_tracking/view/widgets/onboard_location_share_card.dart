import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/features/live_tracking/model/live_tracking_model.dart';
import 'package:egyptianrailways/features/my_trips/data/tickets_repository.dart';
import 'package:flutter/material.dart';

class OnboardLocationShareCard extends StatelessWidget {
  const OnboardLocationShareCard({
    super.key,
    required this.shareMode,
    required this.isSubmitting,
    required this.lastSentAt,
    required this.onContinuousTap,
    required this.onOnceTap,
    required this.onManualReportTap,
  });

  final LocationShareMode shareMode;
  final bool isSubmitting;
  final DateTime? lastSentAt;
  final VoidCallback onContinuousTap;
  final VoidCallback onOnceTap;
  final VoidCallback onManualReportTap;

  @override
  Widget build(BuildContext context) {
    final isContinuous = shareMode == LocationShareMode.continuous;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: isContinuous ? AppColors.successBg : AppColors.sky,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.my_location_rounded,
                  size: 18,
                  color: isContinuous ? AppColors.success : AppColors.ink,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'أنت على متن القطر',
                      style: AppTextStyle.bodyBold.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'شارك موقعك لمساعدة المسافرين في متابعة القطر',
                      style: AppTextStyle.micro.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isContinuous) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.successBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.podcasts_rounded,
                    size: 16,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      lastSentAt != null
                          ? 'التتبع التلقائي شغّال · آخر تحديث ${TicketsRepository.formatHm(lastSentAt!)}'
                          : 'التتبع التلقائي شغّال طوال فترة الرحلة',
                      style: AppTextStyle.captionBold.copyWith(
                        color: AppColors.success,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          _OptionTile(
            icon: isContinuous
                ? Icons.stop_circle_outlined
                : Icons.route_rounded,
            title: isContinuous
                ? 'إيقاف مشاركة الموقع التلقائية'
                : 'تفعيل الموقع طوال فترة الرحلة',
            subtitle: isContinuous
                ? 'اضغط لإيقاف التحديث التلقائي للموقع'
                : 'يرسل موقع القطر تلقائياً أثناء السير',
            isHighlighted: isContinuous,
            isLoading: isSubmitting,
            onTap: isSubmitting ? null : onContinuousTap,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _CompactOptionButton(
                  icon: Icons.pin_drop_outlined,
                  label: 'مرة واحدة',
                  onTap: isSubmitting ? null : onOnceTap,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _CompactOptionButton(
                  icon: Icons.edit_location_alt_outlined,
                  label: 'تبليغ يدوي',
                  onTap: isSubmitting ? null : onManualReportTap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isHighlighted,
    required this.isLoading,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isHighlighted;
  final bool isLoading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isHighlighted ? AppColors.errorBg : AppColors.sky,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: isHighlighted ? AppColors.primary : AppColors.ink,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyle.captionBold.copyWith(
                        color: isHighlighted
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: AppTextStyle.micro.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (isLoading)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                )
              else
                Icon(
                  Icons.chevron_left_rounded,
                  color: isHighlighted ? AppColors.primary : AppColors.textMuted,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactOptionButton extends StatelessWidget {
  const _CompactOptionButton({
    required this.icon,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: AppColors.ink),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: AppTextStyle.captionBold.copyWith(
                    color: AppColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

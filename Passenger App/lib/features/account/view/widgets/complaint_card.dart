import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/features/account/model/complaint_model.dart';
import 'package:flutter/material.dart';

class ComplaintCard extends StatelessWidget {
  const ComplaintCard({
    super.key,
    required this.complaint,
  });

  final ComplaintModel complaint;

  String _localizedType(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'complaint':
        return AppStrings.complaintTypeComplaint;
      case 'suggestion':
        return AppStrings.complaintTypeSuggestion;
      default:
        return raw;
    }
  }

  ({String label, Color bgColor, Color textColor}) _statusStyle(String raw) {
    final normalized = raw.trim().toLowerCase().replaceAll(' ', '');
    switch (normalized) {
      case 'open':
      case 'pending':
      case 'submitted':
      case 'new':
        return (
          label: AppStrings.complaintStatusOpen,
          bgColor: AppColors.warningBg,
          textColor: AppColors.warningTextStrong,
        );
      case 'inprogress':
      case 'in_progress':
      case 'underreview':
      case 'under_review':
      case 'reviewing':
        return (
          label: AppStrings.complaintStatusInProgress,
          bgColor: AppColors.sky,
          textColor: AppColors.ink,
        );
      case 'resolved':
      case 'closed':
      case 'completed':
        return (
          label: AppStrings.complaintStatusResolved,
          bgColor: AppColors.successBg,
          textColor: AppColors.success,
        );
      case 'rejected':
        return (
          label: AppStrings.complaintStatusRejected,
          bgColor: AppColors.errorBg,
          textColor: AppColors.errorTextStrong,
        );
      default:
        return (
          label: raw.isNotEmpty ? raw : AppStrings.complaintStatusOpen,
          bgColor: AppColors.warningBg,
          textColor: AppColors.warningTextStrong,
        );
    }
  }

  String _formatDate(DateTime dateTime) {
    final local = dateTime.toLocal();
    final year = local.year.toString().padLeft(4, '0');
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$year/$month/$day - $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final statusStyle = _statusStyle(complaint.status);
    final responseText = complaint.response?.trim() ?? '';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _localizedType(complaint.type),
                  style: AppTextStyle.bodyBold,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusStyle.bgColor,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  statusStyle.label,
                  style: AppTextStyle.badge.copyWith(
                    color: statusStyle.textColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            complaint.message,
            style: AppTextStyle.body,
          ),
          if (responseText.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.sky,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    AppStrings.supportResponseLabel,
                    style: AppTextStyle.captionBold.copyWith(
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    responseText,
                    style: AppTextStyle.small.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (complaint.createdAt != null) ...[
            const SizedBox(height: 10),
            Text(
              _formatDate(complaint.createdAt!),
              style: AppTextStyle.micro,
            ),
          ],
        ],
      ),
    );
  }
}

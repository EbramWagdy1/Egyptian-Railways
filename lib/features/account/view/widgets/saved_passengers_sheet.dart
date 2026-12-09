import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/core/localization/app_l10n.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:flutter/material.dart';

Future<bool?> showAccountSavedPassengersSheet(
  BuildContext context, {
  required List<PassengerModel> passengers,
  Future<String?> Function(PassengerModel passenger)? onDeletePassenger,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _SavedPassengersSheetBody(
      initialPassengers: passengers,
      onDeletePassenger: onDeletePassenger,
    ),
  );
}

class _SavedPassengersSheetBody extends StatefulWidget {
  const _SavedPassengersSheetBody({
    required this.initialPassengers,
    this.onDeletePassenger,
  });

  final List<PassengerModel> initialPassengers;
  final Future<String?> Function(PassengerModel passenger)? onDeletePassenger;

  @override
  State<_SavedPassengersSheetBody> createState() =>
      _SavedPassengersSheetBodyState();
}

class _SavedPassengersSheetBodyState extends State<_SavedPassengersSheetBody> {
  late List<PassengerModel> _passengers;
  String? _deletingId;
  String? _feedbackMessage;
  bool _feedbackIsError = false;

  @override
  void initState() {
    super.initState();
    _passengers = List<PassengerModel>.from(widget.initialPassengers);
  }

  Future<void> _confirmAndDelete(PassengerModel item) async {
    final id = item.id?.trim() ?? '';
    final onDelete = widget.onDeletePassenger;
    if (id.isEmpty || onDelete == null || _deletingId != null) return;

    final isArabic = AppL10n.isArabic;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          isArabic ? 'حذف الراكب' : 'Delete Passenger',
          style: AppTextStyle.h4,
        ),
        content: Text(
          isArabic
              ? 'هل أنت متأكد من حذف "${item.fullName}" من الركاب المحفوظين؟'
              : 'Are you sure you want to remove "${item.fullName}" from saved passengers?',
          style: AppTextStyle.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              AppStrings.cancel,
              style: AppTextStyle.bodySemiBold.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              isArabic ? 'حذف' : 'Delete',
              style: AppTextStyle.bodyBold.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _deletingId = id;
      _feedbackMessage = null;
    });

    try {
      final serverMessage = await onDelete(item);
      if (!mounted) return;
      setState(() {
        _passengers = _passengers.where((p) => p.id != id).toList();
        _deletingId = null;
        _feedbackIsError = false;
        _feedbackMessage =
            serverMessage ??
            (isArabic ? 'تم حذف الراكب بنجاح' : 'Passenger deleted');
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _deletingId = null;
        _feedbackIsError = true;
        _feedbackMessage = ApiErrorHandler.parseError(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = AppL10n.isArabic;

    return Material(
      color: AppColors.card,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.line,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                AppStrings.savedPassengers,
                style: AppTextStyle.h4,
              ),
              if (_feedbackMessage != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: _feedbackIsError
                        ? AppColors.errorBg
                        : AppColors.successBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _feedbackIsError
                            ? Icons.error_outline_rounded
                            : Icons.check_circle_rounded,
                        size: 18,
                        color: _feedbackIsError
                            ? AppColors.error
                            : AppColors.success,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _feedbackMessage!,
                          style: AppTextStyle.smallSemiBold.copyWith(
                            color: _feedbackIsError
                                ? AppColors.errorTextStrong
                                : AppColors.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),
              if (_passengers.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.people_outline_rounded,
                        size: 40,
                        color: AppColors.textHint,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isArabic
                            ? 'لا يوجد ركاب محفوظين بعد'
                            : 'No saved passengers yet',
                        style: AppTextStyle.small,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.45,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _passengers.length,
                    separatorBuilder: (_, _) => const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.line,
                    ),
                    itemBuilder: (_, index) {
                      final item = _passengers[index];
                      final hasId =
                          item.id != null && item.id!.trim().isNotEmpty;
                      final isDeletingThis = hasId && _deletingId == item.id;
                      final subtitleParts = <String>[
                        if (item.relationship.trim().isNotEmpty)
                          item.relationship.trim(),
                        if (item.nationalId.trim().isNotEmpty)
                          item.nationalId.trim(),
                      ];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AppColors.sky,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.person_outline_rounded,
                            color: AppColors.ink,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          item.fullName,
                          style: AppTextStyle.bodySemiBold,
                        ),
                        subtitle: subtitleParts.isNotEmpty
                            ? Text(
                                subtitleParts.join(' · '),
                                style: AppTextStyle.caption,
                              )
                            : null,
                        trailing: (hasId && widget.onDeletePassenger != null)
                            ? (isDeletingThis
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.error,
                                      ),
                                    )
                                  : IconButton(
                                      onPressed: _deletingId == null
                                          ? () => _confirmAndDelete(item)
                                          : null,
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        color: AppColors.error,
                                        size: 22,
                                      ),
                                      tooltip: isArabic ? 'حذف' : 'Delete',
                                    ))
                            : null,
                      );
                    },
                  ),
                ),
              const SizedBox(height: 14),
              CustomButton(
                text: AppStrings.addNewPassenger,
                height: 48,
                onPressed: _deletingId == null
                    ? () => Navigator.of(context).pop(true)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

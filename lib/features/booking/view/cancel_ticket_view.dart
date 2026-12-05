import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/services/service_locator.dart';
import 'package:egyptianrailways/core/utils/app_assets.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/core/widgets/custom_circle_icon_button.dart';
import 'package:egyptianrailways/features/booking/data/offline_tickets_storage.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:egyptianrailways/features/booking/view/widgets/cancel_ticket_summary_card.dart';
import 'package:egyptianrailways/features/home/view_model/home_cubit.dart';
import 'package:egyptianrailways/features/my_trips/data/tickets_repository.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CancelTicketView extends StatefulWidget {
  const CancelTicketView({
    super.key,
    required this.ticket,
  });

  final TicketDetailsModel ticket;

  @override
  State<CancelTicketView> createState() => _CancelTicketViewState();
}

class _CancelTicketViewState extends State<CancelTicketView> {
  late TicketDetailsModel _ticket;
  String? _warningMessage;
  bool _canCancel = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _ticket = widget.ticket;
    if (_ticket.ticketId.isNotEmpty) {
      _loadPreview();
    }
  }

  Future<void> _loadPreview() async {
    try {
      final preview = await getIt<TicketsRepository>()
          .getCancelPreview(_ticket.ticketId);
      if (!mounted) return;
      setState(() {
        _canCancel = preview.canCancel;
        if (preview.warning != null && preview.warning!.trim().isNotEmpty) {
          _warningMessage = preview.warning!.trim();
        }
        if (preview.ticket != null) {
          _ticket = preview.ticket!;
        }
      });
    } catch (_) {
      // Keep default warning and allow confirm attempt if preview fails.
    }
  }

  Future<void> _confirmCancel() async {
    if (_isSubmitting || !_canCancel) return;
    if (_ticket.ticketId.isEmpty) {
      context.pushReplacement(AppRoutes.ticketCancelled, extra: _ticket);
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final result =
          await getIt<TicketsRepository>().cancelTicket(_ticket.ticketId);
      await getIt<OfflineTicketsStorage>().removeTicket(_ticket.storageKey);
      getIt<HomeCubit>().loadHome(isRefresh: true);

      final cancelledTicket = (result.ticket ?? _ticket).copyWith(
        cancellationReason: result.cancellationReason,
        seatReleased: result.seatReleased,
        rawStatus: 'Cancelled',
      );

      if (!mounted) return;
      context.pushReplacement(
        AppRoutes.ticketCancelled,
        extra: cancelledTicket,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(ApiErrorHandler.parseError(error)),
            backgroundColor: AppColors.error,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final warningText = _warningMessage ?? AppStrings.cancelWarning;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    CustomCircleIconButton(
                      assetPath: AppAssets.iconBack,
                      backgroundColor: AppColors.sky,
                      iconColor: AppColors.ink,
                      onTap: () => context.pop(),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      AppStrings.cancelTicket,
                      style: AppTextStyle.h3,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CancelTicketSummaryCard(ticket: _ticket),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: _canCancel
                              ? AppColors.warningBg
                              : AppColors.errorBg,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              size: 22,
                              color: _canCancel
                                  ? AppColors.warningTextStrong
                                  : AppColors.errorTextStrong,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _canCancel
                                    ? warningText
                                    : AppStrings.cannotCancelTicket,
                                style: AppTextStyle.smallSemiBold.copyWith(
                                  color: _canCancel
                                      ? AppColors.warningTextStrong
                                      : AppColors.errorTextStrong,
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      CustomButton(
                        text: AppStrings.confirmCancel,
                        height: 50,
                        isLoading: _isSubmitting,
                        onPressed: _canCancel ? _confirmCancel : null,
                      ),
                      const SizedBox(height: 10),
                      Material(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: _isSubmitting ? null : () => context.pop(),
                          child: Container(
                            height: 50,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.line),
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              AppStrings.back,
                              style: AppTextStyle.buttonSecondary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

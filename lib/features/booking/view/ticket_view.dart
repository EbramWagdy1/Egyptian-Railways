import 'package:egyptianrailways/core/localization/app_l10n.dart';
import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/services/service_locator.dart';
import 'package:egyptianrailways/core/utils/app_assets.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_circle_icon_button.dart';
import 'package:egyptianrailways/features/booking/data/booking_dummy_data.dart';
import 'package:egyptianrailways/features/booking/data/offline_tickets_storage.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:egyptianrailways/features/booking/view/widgets/ticket_actions_grid.dart';
import 'package:egyptianrailways/features/booking/view/widgets/ticket_passenger_info_card.dart';
import 'package:egyptianrailways/features/booking/view/widgets/ticket_qr_card.dart';
import 'package:egyptianrailways/features/my_trips/data/tickets_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

class TicketView extends StatefulWidget {
  const TicketView({
    super.key,
    this.ticket,
    this.ticketId,
    this.isOfflineMode = false,
  });

  final TicketDetailsModel? ticket;
  final String? ticketId;
  final bool isOfflineMode;

  @override
  State<TicketView> createState() => _TicketViewState();
}

class _TicketViewState extends State<TicketView> {
  late TicketDetailsModel _ticket;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _ticket = widget.ticket ?? BookingDummyData.sampleTicket;
    final id = (widget.ticketId?.isNotEmpty == true)
        ? widget.ticketId!
        : _ticket.ticketId;
    if (!widget.isOfflineMode && id.isNotEmpty) {
      _refreshFromBackend(id);
    }
  }

  Future<void> _refreshFromBackend(String id) async {
    setState(() => _isRefreshing = true);
    try {
      final fetched = await getIt<TicketsRepository>().getTicketDetails(
        id,
        fallbackArrivalTime:
            _ticket.arrivalTime.isNotEmpty && _ticket.arrivalTime != '--:--'
                ? _ticket.arrivalTime
                : null,
        fallbackPlatform: _ticket.platform,
      );
      if (!mounted) return;
      setState(() {
        _ticket = fetched;
        _isRefreshing = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isRefreshing = false);
    }
  }

  Future<void> _saveToPhone() async {
    await getIt<OfflineTicketsStorage>().saveTicket(_ticket);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(AppStrings.ticketSavedToPhone),
          backgroundColor: AppColors.success,
        ),
      );
  }

  Future<void> _shareTicket() async {
    String? shareUrl;
    if (!widget.isOfflineMode && _ticket.ticketId.isNotEmpty) {
      try {
        shareUrl = await getIt<TicketsRepository>()
            .createShareLink(_ticket.ticketId);
      } catch (_) {
        shareUrl = null;
      }
    }

    final summary =
        '${AppStrings.train} ${_ticket.trainNumber} · '
        '${AppL10n.localizeStation(_ticket.fromStation)} ${AppL10n.routeArrow} ${AppL10n.localizeStation(_ticket.toStation)} · '
        '${_ticket.departureTime} ${AppL10n.routeArrow} ${_ticket.arrivalTime} · '
        '${AppStrings.carAndSeat(_ticket.carNumber, _ticket.seatNumber)} · '
        '${AppStrings.bookingNumber}: ${_ticket.bookingNumber}'
        '${shareUrl != null ? '\n$shareUrl' : ''}';
    await Clipboard.setData(ClipboardData(text: summary));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            shareUrl != null
                ? AppStrings.shareLinkCopied
                : AppStrings.ticketDetailsCopied,
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final badgeBg =
        _ticket.isActivated ? AppColors.successBg : AppColors.warningBg;
    final badgeColor =
        _ticket.isActivated ? AppColors.success : AppColors.warningText;
    final lowerStatus = _ticket.rawStatus.trim().toLowerCase();
    final isCancelled = lowerStatus.contains('cancel') ||
        lowerStatus.contains('expired') ||
        lowerStatus.contains('completed');

    return Scaffold(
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
                    Text(
                      AppStrings.yourTicket,
                      style: AppTextStyle.h3,
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        _ticket.statusLabel,
                        style: AppTextStyle.badge.copyWith(color: badgeColor),
                      ),
                    ),
                  ],
                ),
              ),
              if (_isRefreshing)
                const LinearProgressIndicator(
                  minHeight: 2,
                  color: AppColors.primary,
                  backgroundColor: AppColors.line,
                ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TicketQrCard(ticket: _ticket),
                      const SizedBox(height: 12),
                      TicketPassengerInfoCard(ticket: _ticket),
                      const SizedBox(height: 12),
                      TicketActionsGrid(
                        onSaveTap: _saveToPhone,
                        onShareTap: _shareTicket,
                        onEditTap: () => context.pop(),
                        onCancelTap: (widget.isOfflineMode ||
                                isCancelled ||
                                _ticket.ticketId.isEmpty)
                            ? null
                            : () => context.push(
                                  AppRoutes.cancelTicket,
                                  extra: _ticket,
                                ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        AppStrings.activateBeforeNote(
                          _ticket.activationDeadline,
                        ),
                        textAlign: TextAlign.center,
                        style: AppTextStyle.small,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }
}

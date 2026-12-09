import 'package:egyptianrailways/core/localization/app_l10n.dart';
import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/services/service_locator.dart';
import 'package:egyptianrailways/core/utils/app_assets.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_circle_icon_button.dart';
import 'package:egyptianrailways/features/booking/data/offline_tickets_storage.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SavedTicketsView extends StatefulWidget {
  const SavedTicketsView({super.key});

  @override
  State<SavedTicketsView> createState() => _SavedTicketsViewState();
}

class _SavedTicketsViewState extends State<SavedTicketsView> {
  final OfflineTicketsStorage _storage = getIt<OfflineTicketsStorage>();
  late List<TicketDetailsModel> _tickets;

  @override
  void initState() {
    super.initState();
    _tickets = _storage.getSavedTickets();
  }

  Future<void> _removeTicket(TicketDetailsModel ticket) async {
    await _storage.removeTicket(ticket.storageKey);
    if (!mounted) return;
    setState(() {
      _tickets = _storage.getSavedTickets();
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AppStrings.ticketRemovedFromSaved)),
      );
  }

  Future<void> _openTicket(TicketDetailsModel ticket) async {
    await context.push(
      AppRoutes.ticket,
      extra: TicketViewArgs(
        ticket: ticket,
        ticketId: ticket.ticketId,
        isOfflineMode: true,
      ),
    );
    if (!mounted) return;
    setState(() {
      _tickets = _storage.getSavedTickets();
    });
  }

  @override
  Widget build(BuildContext context) {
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
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        AppStrings.savedTicketsTitle,
                        style: AppTextStyle.h3,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _tickets.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 84,
                                height: 84,
                                decoration: const BoxDecoration(
                                  color: AppColors.sky,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.confirmation_number_outlined,
                                  size: 38,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                AppStrings.noSavedTicketsYet,
                                textAlign: TextAlign.center,
                                style: AppTextStyle.body,
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: _tickets.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final ticket = _tickets[index];
                          final badgeBg = ticket.isActivated
                              ? AppColors.successBg
                              : AppColors.warningBg;
                          final badgeColor = ticket.isActivated
                              ? AppColors.success
                              : AppColors.warningText;

                          return DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: const [
                                BoxShadow(
                                  color: AppColors.shadow,
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Material(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(16),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () => _openTicket(ticket),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              '${AppL10n.localizeStation(ticket.fromStation)} ${AppL10n.routeArrow} ${AppL10n.localizeStation(ticket.toStation)}',
                                              style: AppTextStyle.bodyBold
                                                  .copyWith(fontSize: 15),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: badgeBg,
                                              borderRadius:
                                                  BorderRadius.circular(99),
                                            ),
                                            child: Text(
                                              ticket.statusLabel,
                                              style: AppTextStyle.badge
                                                  .copyWith(color: badgeColor),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '${ticket.dateLabel} · ${ticket.departureTime} ${AppL10n.routeArrow} ${ticket.arrivalTime}',
                                        style: AppTextStyle.caption,
                                      ),
                                      const SizedBox(height: 10),
                                      const Divider(
                                        height: 1,
                                        color: AppColors.line,
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              '${AppStrings.trainNumber(ticket.trainNumber)} · ${AppStrings.carAndSeat(ticket.carNumber, ticket.seatNumber)}',
                                              style: AppTextStyle.caption,
                                            ),
                                          ),
                                          IconButton(
                                            onPressed: () =>
                                                _removeTicket(ticket),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                            icon: const Icon(
                                              Icons.delete_outline_rounded,
                                              size: 20,
                                              color: AppColors.textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      );
  }
}

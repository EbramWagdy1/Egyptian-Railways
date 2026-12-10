import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/identity_verification_dialog.dart';
import '../../core/utils/formatters.dart';
import '../../data/services/cashier_api_service.dart';
import '../activation_success/activation_success_screen.dart';
import 'ticket_fine_widgets.dart';

class TicketFineScreen extends StatelessWidget {
  final Map<String, dynamic>? scanResult;
  final String source;
  final bool returnAfterActivation;
  final CashierApiService _cashierApi = CashierApiService();
  TicketFineScreen({
    super.key,
    this.scanResult,
    this.source = 'ManualEntry',
    this.returnAfterActivation = false,
  });

  Future<void> _collectFineAndActivate(BuildContext context) async {
    final ticket = scanResult?['ticket'] is Map
        ? Map<String, dynamic>.from(scanResult!['ticket'] as Map)
        : null;
    final ticketId = ticket?['ticketId']?.toString();
    if (ticketId == null || ticketId.isEmpty) return;
    final identity = await showIdentityVerificationDialog(
      context,
      passengers: [
        PassengerIdentityInfo.fromMap(ticket ?? const <String, dynamic>{}),
      ],
    );
    if (identity == null || !context.mounted) return;
    try {
      final activationResult = await _cashierApi.activateTicket(
        ticketId: ticketId,
        idVerified: identity.idVerified,
        nameMatches: identity.nameMatches,
        collectFine: true,
        source: source,
      );
      if (!context.mounted) return;
      if (returnAfterActivation) {
        Navigator.pop(context, activationResult);
        return;
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              ActivationSuccessScreen(activationResult: activationResult),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticket = scanResult?['ticket'] is Map
        ? Map<String, dynamic>.from(scanResult!['ticket'] as Map)
        : null;
    final reference = ticket?['bookingReference']?.toString() ?? '';
    final fineAmount =
        double.tryParse(ticket?['outstandingFineAmount']?.toString() ?? '') ??
            0;
    final route =
        '${ticket?['fromStation']?.toString() ?? ''} ← ${ticket?['toStation']?.toString() ?? ''}';
    final departure = ticket?['departure']?.toString() ?? '';
    final train = ticket?['trainNumber']?.toString() ?? '';
    final travelDate = ticket?['travelDate']?.toString() ?? '';
    final carriage =
        int.tryParse(ticket?['carriageNumber']?.toString() ?? '') ?? 0;
    final seat = int.tryParse(ticket?['seatNumber']?.toString() ?? '') ?? 0;
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppStrings.ticketDetailsTitle,
                          style: AppFonts.sectionTitle.copyWith(fontSize: 22)),
                      Text(
                        reference.isEmpty
                            ? 'بانتظار التفعيل'
                            : 'بانتظار التفعيل · $reference',
                        style: AppFonts.subtitle,
                      ),
                    ],
                  ),
                  const CircularBackButton(),
                ],
              ),
              const SizedBox(height: 18),
              FineTicketHeaderCard(
                route: route,
                departure: departure,
                arrival: '',
                details:
                    'قطار $train · $travelDate · عربة $carriage · كرسي $seat',
              ),
              const SizedBox(height: 14),
              DueFineAlertCard(
                message: fineAmount > 0
                    ? 'تتطلب التذكرة تحصيل غرامة ${formatCurrencyAmount(fineAmount)} قبل التفعيل.'
                    : 'تتطلب التذكرة تحصيل الغرامة قبل التفعيل.',
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${formatCurrencyAmount(fineAmount)} ${AppStrings.currency}',
                    style: AppFonts.bodyBold
                        .copyWith(color: AppColors.primaryRed, fontSize: 18),
                  ),
                  const Text(
                    'الغرامة المطلوبة',
                    style: AppFonts.subtitle,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.softBlueBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.navyDark, width: 1.5),
                ),
                child: const Text('نقدي', style: AppFonts.bodyBold),
              ),
              const Spacer(),
              PrimaryActionButton(
                label: AppStrings.collectFineAndActivate,
                onPressed: () => _collectFineAndActivate(context),
              ),
              const SizedBox(height: 10),
              SecondaryActionButton(
                label: AppStrings.scanAnotherTicket,
                onPressed: () {
                  if (returnAfterActivation) {
                    Navigator.pop(context);
                  } else {
                    Navigator.pop(context, true);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

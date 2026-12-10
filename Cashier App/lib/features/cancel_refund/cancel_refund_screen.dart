import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/services/cashier_api_service.dart';
import '../../core/network/api_exception.dart';
import 'cancel_refund_widgets.dart';

class CancelRefundScreen extends StatefulWidget {
  final String? initialReference;
  final num? initialPrice;

  const CancelRefundScreen({
    super.key,
    this.initialReference,
    this.initialPrice,
  });

  @override
  State<CancelRefundScreen> createState() => _CancelRefundScreenState();
}

class _CancelRefundScreenState extends State<CancelRefundScreen> {
  final _codeController = TextEditingController();
  String _reason = 'PassengerRequest';
  final CashierApiService _cashierApi = CashierApiService();
  Map<String, dynamic>? _booking;
  num _refundedAmount = 0;
  bool _isLoadingBooking = false;
  bool _bookingCancellable = false;
  final String _idempotencyKey =
      'cashier-${DateTime.now().microsecondsSinceEpoch}';

  @override
  void initState() {
    super.initState();
    final reference = widget.initialReference?.trim();
    if (reference != null && reference.isNotEmpty) {
      _codeController.text = reference;
      _loadBooking();
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final train = _booking?['trainNumber']?.toString() ?? '';
    final from = _booking?['fromStation']?.toString() ?? '';
    final to = _booking?['toStation']?.toString() ?? '';
    final travelDate = _booking?['travelDate']?.toString() ?? '';
    final departure = _booking?['departure']?.toString() ?? '';
    final carriage =
        int.tryParse(_booking?['carriageNumber']?.toString() ?? '') ?? 0;
    final seat = int.tryParse(_booking?['seatNumber']?.toString() ?? '') ?? 0;
    final initialPrice =
        _codeController.text.trim() == widget.initialReference?.trim()
            ? widget.initialPrice
            : null;
    final ticketPrice = num.tryParse(
          (_booking?['price'] ?? _booking?['amount'])?.toString() ?? '',
        ) ??
        initialPrice ??
        0;
    final canCancel = _bookingCancellable;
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
                      Text(AppStrings.cancelAndRefundTitle,
                          style: AppFonts.sectionTitle.copyWith(fontSize: 22)),
                      const Text(AppStrings.cancelAndRefundSubtitle,
                          style: AppFonts.subtitle),
                    ],
                  ),
                  const CircularBackButton(),
                ],
              ),
              const SizedBox(height: 16),
              const Text(AppStrings.bookingNumber, style: AppFonts.subtitle),
              const SizedBox(height: 6),
              Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.navyDark, width: 1.5),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: AppColors.slateGray),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _codeController,
                        textInputAction: TextInputAction.search,
                        onChanged: (_) {
                          if (_booking != null) {
                            setState(() {
                              _booking = null;
                              _bookingCancellable = false;
                            });
                          }
                        },
                        onSubmitted: (_) => _loadBooking(),
                        style: AppFonts.bodyBold,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'بحث',
                      onPressed: _isLoadingBooking ? null : _loadBooking,
                      icon: const Icon(Icons.search),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (_isLoadingBooking)
                const Center(child: CircularProgressIndicator())
              else if (_booking == null)
                const Text(
                  'أدخل رقم الحجز واضغط Enter لعرض بيانات التذكرة',
                  style: AppFonts.subtitle,
                )
              else
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(train.isEmpty ? '' : 'قطار $train',
                              style: AppFonts.subtitle),
                          Text(
                            '$from ← $to',
                            style: AppFonts.bodyBold.copyWith(fontSize: 17),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$travelDate · $departure · عربة $carriage · كرسي $seat',
                        style: AppFonts.bodyRegular,
                      ),
                      if (!canCancel)
                        const Padding(
                          padding: EdgeInsets.only(top: 6),
                          child: Text(
                            'لا يمكن إلغاء هذه التذكرة لأنها لم تعد معلقة',
                            style: TextStyle(color: AppColors.primaryRed),
                          ),
                        ),
                      const Divider(height: 20, color: AppColors.borderLight),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _booking?['passengerName']?.toString() ?? '',
                            style: AppFonts.bodyBold,
                          ),
                          const Text('الراكب', style: AppFonts.subtitle),
                        ],
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 14),
              const Text(AppStrings.cancelReason, style: AppFonts.subtitle),
              const SizedBox(height: 6),
              InkWell(
                onTap: () {
                  setState(() {
                    _reason =
                        _reason == 'PassengerRequest'
                            ? 'PlansChanged'
                            : 'PassengerRequest';
                  });
                },
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  height: 50,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Icon(Icons.chevron_left,
                          color: AppColors.slateGray),
                      Text(
                        _reason == 'PassengerRequest'
                            ? 'طلب الراكب'
                            : 'تأجيل السفر',
                        style: AppFonts.bodyBold,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              RefundSummaryCard(
                ticketPrice: ticketPrice,
                refundMethod: 'نقدي',
                refundedAmount: _refundedAmount,
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.warningBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Text(
                        AppStrings.cancelWarningNote,
                        style: AppFonts.bodyMedium
                            .copyWith(color: AppColors.warningBrown),
                        textAlign: TextAlign.right,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.warning_amber_rounded,
                        color: AppColors.warningBrown, size: 20),
                  ],
                ),
              ),
              const Spacer(),
              PrimaryActionButton(
                label: AppStrings.confirmCancelRefund,
                onPressed: canCancel ? _cancelAndRefund : null,
              ),
              const SizedBox(height: 10),
              SecondaryActionButton(
                label: AppStrings.back,
                isOutlined: true,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _loadBooking() async {
    final reference = _codeController.text.trim();
    if (reference.isEmpty || _isLoadingBooking) return;
    setState(() => _isLoadingBooking = true);
    try {
      final tickets = await _cashierApi.findBooking(reference);
      if (!mounted) return;
      final matches = tickets.whereType<Map>().toList();
      if (matches.isEmpty) {
        throw StateError('لم يتم العثور على تذكرة لهذا الرقم');
      }
      final parsedTickets = matches
          .map((ticket) => Map<String, dynamic>.from(ticket))
          .toList();
      final totalPrice = parsedTickets.fold<num>(
        0,
        (total, ticket) =>
            total +
            (num.tryParse(ticket['price']?.toString() ?? '') ?? 0),
      );
      setState(() {
        _booking = {
          ...parsedTickets.first,
          if (totalPrice > 0) 'price': totalPrice,
        };
        _bookingCancellable = parsedTickets.every(
          (ticket) =>
              (ticket['status']?.toString().toLowerCase() ?? '') ==
              'pendingactivation',
        );
      });
    } catch (error) {
      if (!mounted) return;
      final message = error is ApiException ? error.message : error.toString();
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _isLoadingBooking = false);
    }
  }

  Future<void> _cancelAndRefund() async {
    if (_isLoadingBooking) return;
    if (_booking == null) {
      await _loadBooking();
      return;
    }
    try {
      final cancelled = await _cashierApi.cancelBooking(
        reference: _codeController.text.trim(),
        reason: _reason,
        idempotencyKey: _idempotencyKey,
      );
      if (!mounted) return;
      setState(() {
        _refundedAmount = num.tryParse(
              cancelled['refundAmount']?.toString() ?? '',
            ) ??
            0;
      });
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      final message =
          error is ApiException ? error.message : 'تعذر إلغاء الحجز';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

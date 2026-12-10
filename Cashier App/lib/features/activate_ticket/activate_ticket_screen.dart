import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/identity_verification_dialog.dart';
import '../../data/models.dart';
import '../../data/services/cashier_api_service.dart';
import '../../core/network/api_exception.dart';
import '../home/home_screen.dart';
import '../booking/booking_screen.dart';
import '../transactions/transactions_screen.dart';
import '../shift_closing/shift_closing_screen.dart';
import '../activation_success/activation_success_screen.dart';
import '../activation_error/activation_error_screen.dart';
import '../ticket_fine/ticket_fine_screen.dart';
import 'activate_ticket_widgets.dart';
import 'qr_scanner_screen.dart';

class ActivateTicketScreen extends StatefulWidget {
  const ActivateTicketScreen({super.key});

  @override
  State<ActivateTicketScreen> createState() => _ActivateTicketScreenState();
}

class _ActivateTicketScreenState extends State<ActivateTicketScreen> {
  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  bool _isBookingNumberMode = true;
  final _searchController = TextEditingController();
  final CashierApiService _cashierApi = CashierApiService();
  Map<String, dynamic>? _scannedTicket;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scannedTicket = _scannedTicket?['ticket'] is Map
        ? Map<String, dynamic>.from(_scannedTicket!['ticket'] as Map)
        : null;
    final ticketStatus =
        scannedTicket?['status']?.toString().toLowerCase() ?? '';
    final ticket = scannedTicket == null
        ? null
        : TicketTransactionModel(
            ticketCode: scannedTicket['bookingReference']?.toString() ?? '',
            fromStation: scannedTicket['fromStation']?.toString() ?? '',
            toStation: scannedTicket['toStation']?.toString() ?? '',
            trainNumber: scannedTicket['trainNumber']?.toString() ?? '',
            dateText: scannedTicket['travelDate']?.toString() ?? '',
            departureTime: scannedTicket['departure']?.toString() ?? '',
            arrivalTime: '',
            coachNumber: int.tryParse(
                  scannedTicket['carriageNumber']?.toString() ?? '',
                ) ??
                0,
            seatNumber: int.tryParse(
                  scannedTicket['seatNumber']?.toString() ?? '',
                ) ??
                0,
            price: num.tryParse(scannedTicket['price']?.toString() ?? '') ?? 0,
            timeStamp: '',
            paymentMethod: scannedTicket['paymentMethod']?.toString().trim() ?? '',
            bookingChannel: '',
            status: ticketStatus == 'activated'
                ? TicketStatusType.activated
                : ticketStatus == 'cancelled' || ticketStatus == 'autocancelled'
                    ? TicketStatusType.cancelled
                    : TicketStatusType.pending,
          );

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 2,
        onTap: (i) {
          if (i == 2) return;
          final pages = [
            const HomeScreen(),
            const BookingScreen(),
            const ActivateTicketScreen(),
            const TransactionsScreen(),
            const ShiftClosingScreen(),
          ];
          Navigator.pushReplacement(
              context, MaterialPageRoute(builder: (_) => pages[i]));
        },
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppStrings.activateTicketTitle,
                  style: AppFonts.sectionTitle.copyWith(fontSize: 24)),
              const Text(AppStrings.activateTicketSubtitle,
                  style: AppFonts.subtitle),
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.successBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.successGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppStrings.qrScannerConnected,
                      style: AppFonts.bodyMedium
                          .copyWith(color: AppColors.successGreen),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ActivateModeSwitcher(
                isBookingNumberMode: _isBookingNumberMode,
                onChanged: (isBookingNumberMode) {
                  setState(() => _isBookingNumberMode = isBookingNumberMode);
                  if (!isBookingNumberMode) _openQrScanner();
                },
              ),
              const SizedBox(height: 14),
              const Text(AppStrings.bookingNumber, style: AppFonts.subtitle),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 50,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(14),
                        border:
                            Border.all(color: AppColors.navyDark, width: 1.5),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search, color: AppColors.slateGray),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              style: AppFonts.bodyBold,
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _search,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.navyDark,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(AppStrings.search,
                          style: AppFonts.buttonText),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ticket == null
                    ? const SizedBox.shrink()
                    : SingleChildScrollView(
                        child: TicketPreviewCard(
                          ticket: ticket,
                          passengerName:
                              scannedTicket?['passengerName']?.toString(),
                          nationalId:
                              (scannedTicket?['nationalId'] ??
                                      scannedTicket?['nationalIdNumber'])
                                  ?.toString(),
                          passportNumber:
                              scannedTicket?['passportNumber']?.toString(),
                        ),
                      ),
              ),
              const SizedBox(height: 12),
              PrimaryActionButton(
                label: AppStrings.activateTicket,
                icon: Icons.check,
                onPressed: _activate,
              ),
              const SizedBox(height: 10),
              SecondaryActionButton(
                label: AppStrings.scanAnotherTicket,
                icon: Icons.camera_alt_outlined,
                onPressed: _openQrScanner,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openQrScanner() async {
    final value = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const QrScannerScreen()),
    );
    if (!mounted || value == null || value.isEmpty) return;
    _searchController.text = value;
    setState(() => _isBookingNumberMode = false);
    await _search();
  }

  Future<void> _search() async {
    final code = _searchController.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أدخل رقم الحجز أو امسح رمز QR')),
      );
      return;
    }
    setState(() => _scannedTicket = null);
    try {
      late final Map<String, dynamic> result;
      if (_isBookingNumberMode) {
        if (_isUuid(code)) {
          final ticket = await _cashierApi.ticket(code);
          result = {
            'ticket': ticket,
            'fineDue': _hasFineDue(ticket),
          };
        } else {
          final tickets = (await _cashierApi.findBooking(code))
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item))
              .toList();
          if (tickets.isEmpty) {
            throw Exception('لم يتم العثور على تذاكر لهذا الرقم');
          }
          final selectedTicket = tickets.firstWhere(
            (item) => _isPendingActivation(item['status']),
            orElse: () => tickets.firstWhere(
              (item) => _isAlreadyActivated(item['status']),
              orElse: () => tickets.firstWhere(
                _hasFineDue,
                orElse: () =>
                    throw Exception('لا توجد تذاكر صالحة للتفعيل لهذا الرقم'),
              ),
            ),
          );
          result = {
            'ticket': selectedTicket,
            'fineDue': _hasFineDue(selectedTicket),
          };
        }
      } else {
        try {
          result = await _cashierApi.scanTicket(
            code: code,
            source: 'QrCamera',
          );
        } on ApiException catch (error) {
          if (error.statusCode == 404 && _isUuid(code)) {
            final ticket = await _cashierApi.ticket(code);
            result = {
              'ticket': ticket,
              'fineDue': _hasFineDue(ticket),
            };
          } else {
            rethrow;
          }
        }
      }
      if (!mounted) return;
      setState(() => _scannedTicket = result);
      if (_isAlreadyActivated(
        (result['ticket'] as Map?)?['status'],
      )) {
        final scanAnother = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => ActivationErrorScreen(scanResult: result),
          ),
        );
        if (scanAnother == true && mounted) {
          setState(() {
            _scannedTicket = null;
            _searchController.clear();
            _isBookingNumberMode = true;
          });
        }
        return;
      }
      if (result['fineDue'] == true) {
        final scanAnother = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => TicketFineScreen(
              scanResult: result,
              source: _isBookingNumberMode ? 'ManualEntry' : 'QrCamera',
            ),
          ),
        );
        if (scanAnother == true && mounted) _clearScannedTicket();
      }
    } catch (error) {
      if (error is ApiException &&
          !_isBookingNumberMode &&
          await _handleQrScanError(error)) {
        return;
      }
      if (!mounted) return;
      final message =
          error is ApiException ? error.message : 'تعذر العثور على التذكرة';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<bool> _handleQrScanError(ApiException error) async {
    final envelope = error.details?['data'];
    if (envelope is! Map) return false;
    final code = envelope['code']?.toString();
    final rawDetails = envelope['details'];
    if (rawDetails is! Map) return false;
    final details = Map<String, dynamic>.from(rawDetails);

    Map<String, dynamic>? ticket;
    if (code == 'AlreadyActivated') {
      final rawTicket = details['ticket'];
      if (rawTicket is Map) {
        ticket = Map<String, dynamic>.from(rawTicket);
      }
    } else if (code == 'FineDue') {
      final ticketId = details['ticketId']?.toString();
      if (ticketId == null || ticketId.isEmpty) return false;
      try {
        ticket = await _cashierApi.ticket(ticketId);
      } catch (lookupError) {
        if (!mounted) return true;
        final message = lookupError is ApiException
            ? lookupError.message
            : 'تعذر تحميل بيانات التذكرة';
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
        return true;
      }
    } else {
      return false;
    }

    if (ticket == null || !mounted) return true;
    final alreadyActivated = code == 'AlreadyActivated';
    final result = {'ticket': ticket, 'fineDue': !alreadyActivated};
    setState(() => _scannedTicket = result);

    final scanAnother = alreadyActivated
        ? await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) => ActivationErrorScreen(scanResult: result),
            ),
          )
        : await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) => TicketFineScreen(
                scanResult: result,
                source: 'QrCamera',
              ),
            ),
          );
    if (scanAnother == true && mounted) _clearScannedTicket();
    return true;
  }

  Future<void> _activate() async {
    final ticket = _scannedTicket?['ticket'] is Map
        ? Map<String, dynamic>.from(_scannedTicket!['ticket'] as Map)
        : null;
    final ticketId = ticket?['ticketId']?.toString();
    if (ticketId == null || ticketId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ابحث عن التذكرة أولاً')),
      );
      return;
    }
    final status = ticket?['status'];
    if (status != null && !_isPendingActivation(status)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حالة التذكرة ($status) لا تسمح بالتفعيل')),
      );
      return;
    }
    final identity = await showIdentityVerificationDialog(
      context,
      passengers: [
        PassengerIdentityInfo.fromMap(ticket ?? const <String, dynamic>{}),
      ],
    );
    if (identity == null || !mounted) return;
    try {
      final activationResult = await _cashierApi.activateTicket(
        ticketId: ticketId,
        idVerified: identity.idVerified,
        nameMatches: identity.nameMatches,
        source: _isBookingNumberMode ? 'ManualEntry' : 'QrCamera',
      );
      if (!mounted) return;
      final scanAnother = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) =>
              ActivationSuccessScreen(activationResult: activationResult),
        ),
      );
      if (scanAnother == true && mounted) {
        setState(() {
          _scannedTicket = null;
          _searchController.clear();
          _isBookingNumberMode = true;
        });
      }
    } catch (error) {
      if (!mounted) return;
      if (error is ApiException &&
          error.statusCode == 422 &&
          _scannedTicket?['ticket'] is Map) {
        final ticket =
            Map<String, dynamic>.from(_scannedTicket!['ticket'] as Map);
        final fineAmount =
            num.tryParse(ticket['outstandingFineAmount']?.toString() ?? '') ??
                0;
        final details = '${error.message} ${error.details}'.toLowerCase();
        if (fineAmount > 0 ||
            details.contains('finedue') ||
            details.contains('fine due')) {
          final scanAnother = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) => TicketFineScreen(
                scanResult: _scannedTicket,
                source: _isBookingNumberMode ? 'ManualEntry' : 'QrCamera',
              ),
            ),
          );
          if (scanAnother == true && mounted) _clearScannedTicket();
          return;
        }
      }
      final message =
          error is ApiException ? error.message : 'تعذر تفعيل التذكرة';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  bool _isUuid(String value) => _uuidPattern.hasMatch(value);

  bool _isPendingActivation(Object? status) {
    final normalized =
        status?.toString().toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
    return normalized == 'pending' ||
        normalized == 'pendingactivation' ||
        normalized == '1';
  }

  bool _isAlreadyActivated(Object? status) {
    final normalized =
        status?.toString().toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
    return normalized == 'activated' || normalized == '2';
  }

  bool _hasFineDue(Map<String, dynamic> ticket) {
    final normalizedStatus = ticket['status']
        ?.toString()
        .toLowerCase()
        .replaceAll(RegExp('[^a-z0-9]'), '');
    final amount =
        num.tryParse(ticket['outstandingFineAmount']?.toString() ?? '') ?? 0;
    return normalizedStatus == 'autocancelled' && amount > 0;
  }

  void _clearScannedTicket() {
    setState(() {
      _scannedTicket = null;
      _searchController.clear();
      _isBookingNumberMode = true;
    });
  }
}

import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/models.dart';
import '../../data/services/cashier_api_service.dart';
import '../../core/network/api_exception.dart';
import '../home/home_screen.dart';
import '../booking/booking_screen.dart';
import '../activate_ticket/activate_ticket_screen.dart';
import '../transactions/transactions_screen.dart';
import '../login/login_screen.dart';
import '../../data/services/staff_auth_service.dart';
import 'shift_closing_widgets.dart';

class ShiftClosingScreen extends StatefulWidget {
  const ShiftClosingScreen({super.key});

  @override
  State<ShiftClosingScreen> createState() => _ShiftClosingScreenState();
}

class _ShiftClosingScreenState extends State<ShiftClosingScreen> {
  final _cashController = TextEditingController();
  final _differenceNoteController = TextEditingController();
  final CashierApiService _cashierApi = CashierApiService();
  String? _shiftId;
  ShiftSummaryModel? _summary;
  StaffSessionModel? _staff;
  double _expectedCash = 0;
  bool _isLoading = true;
  String? _loadError;

  double? get _countedCash => double.tryParse(
        _cashController.text.replaceAll(',', '').trim(),
      );

  double? get _cashDifference {
    final countedCash = _countedCash;
    return countedCash == null ? null : countedCash - _expectedCash;
  }

  @override
  void initState() {
    super.initState();
    _loadCurrentShift();
  }

  Future<void> _loadCurrentShift() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final shift = await _cashierApi.currentShift();
      if (!mounted) return;
      setState(() {
        _shiftId = shift['shiftId']?.toString();
        _summary = ShiftSummaryModel.fromJson(shift);
        _expectedCash =
            double.tryParse(shift['expectedCash']?.toString() ?? '') ?? 0;
        _cashController.text = _expectedCash.toStringAsFixed(2);
        _staff = StaffSessionModel(
          employeeCode: '',
          employeeName: shift['cashierName']?.toString() ?? '',
          stationName: shift['station']?.toString() ?? '',
          windowName: 'شباك ${shift['windowNumber']?.toString() ?? ''}',
          shiftTime: '',
        );
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = error.toString();
      });
    }
  }

  @override
  void dispose() {
    _cashController.dispose();
    _differenceNoteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final difference = _cashDifference;
    final differenceColor = difference == null || difference == 0
        ? AppColors.successGreen
        : AppColors.primaryRed;
    final s = _summary ??
        const ShiftSummaryModel(
          soldCount: 0,
          activatedCount: 0,
          cancelledCount: 0,
          finesCount: 0,
          cashRevenue: 0,
          cashPercentage: 0,
          cardRevenue: 0,
          cardPercentage: 0,
          walletRevenue: 0,
          walletPercentage: 0,
          totalRevenue: 0,
          pendingTicketsNextShift: 0,
        );
    final staff = _staff ??
        const StaffSessionModel(
          employeeCode: '',
          employeeName: '',
          stationName: '',
          windowName: '',
          shiftTime: '',
        );

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 4,
        onTap: (i) {
          if (i == 4) return;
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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'تعذر تحميل بيانات الوردية: $_loadError',
                          textAlign: TextAlign.center,
                          style: AppFonts.bodyMedium,
                        ),
                        TextButton(
                          onPressed: _loadCurrentShift,
                          child: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  ),
                )
              : SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppStrings.shiftClosingTitle,
                  style: AppFonts.sectionTitle.copyWith(fontSize: 24)),
              Text(
                '${staff.shiftTime} · ${staff.windowName} · ${staff.employeeName}',
                style: AppFonts.subtitle,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  ShiftStatBox(label: 'مباعة', value: '${s.soldCount}'),
                  const SizedBox(width: 8),
                  ShiftStatBox(label: 'مفعّلة', value: '${s.activatedCount}'),
                  const SizedBox(width: 8),
                  ShiftStatBox(
                    label: 'ملغاة',
                    value: '${s.cancelledCount}',
                    valueColor: AppColors.primaryRed,
                  ),
                  const SizedBox(width: 8),
                  ShiftStatBox(label: 'غرامات', value: '${s.finesCount}'),
                ],
              ),
              const SizedBox(height: 14),
              RevenueBreakdownCard(
                cashAmount: s.cashRevenue,
                cashPercent: s.cashPercentage,
                cardAmount: s.cardRevenue,
                cardPercent: s.cardPercentage,
                walletAmount: s.walletRevenue,
                walletPercent: s.walletPercentage,
                totalAmount: s.totalRevenue,
              ),
              const SizedBox(height: 14),
              const Text(
                'النقدي الفعلي في الدرج',
                style: AppFonts.subtitle,
              ),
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
                    const Text(AppStrings.currency, style: AppFonts.bodyBold),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TextField(
                        controller: _cashController,
                        textAlign: TextAlign.left,
                        style: AppFonts.bodyBold.copyWith(fontSize: 17),
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                decoration: BoxDecoration(
                  color: difference == null || difference == 0
                      ? AppColors.successBg
                      : AppColors.errorBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      difference == null
                          ? '-- ${AppStrings.currency}'
                          : '${difference.toStringAsFixed(2)} ${AppStrings.currency}',
                      style:
                          AppFonts.bodyBold.copyWith(color: differenceColor),
                    ),
                    Text(
                      difference == null || difference == 0
                          ? 'الفرق · مطابق'
                          : difference > 0
                              ? 'الفرق · زيادة'
                              : 'الفرق · عجز',
                      style: AppFonts.bodyMedium
                          .copyWith(color: differenceColor),
                    ),
                  ],
                ),
              ),
              if (difference != null && difference != 0) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: _differenceNoteController,
                  maxLength: 200,
                  decoration: const InputDecoration(
                    labelText: 'سبب الفرق (مطلوب)',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: AppColors.white,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.warningBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Text(
                        '${s.pendingTicketsNextShift} تذكرة بانتظار التفعيل هتفضل متاحة للوردية الجاية.',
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
              const SizedBox(height: 16),
              PrimaryActionButton(
                label: AppStrings.closeShiftLogout,
                icon: Icons.lock_outline,
                onPressed:
                    _isLoading || _shiftId == null ? null : _closeShift,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _closeShift() async {
    final shiftId = _shiftId;
    if (shiftId == null || shiftId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر تحميل رقم الوردية')),
      );
      return;
    }

    final countedCash = _countedCash;
    if (countedCash == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أدخل مبلغ النقد الصحيح')),
      );
      return;
    }
    if (countedCash < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا يمكن أن يكون النقد الفعلي سالبًا')),
      );
      return;
    }
    final difference = countedCash - _expectedCash;
    final differenceNote = _differenceNoteController.text.trim();
    if (difference != 0 && differenceNote.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أدخل سبب الفرق قبل إغلاق الوردية')),
      );
      return;
    }

    try {
      await _cashierApi.closeShift(
        shiftId: shiftId,
        countedCash: countedCash,
        differenceNote: differenceNote.isEmpty ? null : differenceNote,
      );
      await StaffAuthService().logout();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    } catch (error) {
      if (!mounted) return;
      final message =
          error is ApiException ? error.message : 'تعذر إغلاق الوردية';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

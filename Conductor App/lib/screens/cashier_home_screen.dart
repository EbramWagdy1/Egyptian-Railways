import 'package:flutter/material.dart';

import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../widgets/cashier_ticket_widgets.dart';
import 'scan_ticket_screen.dart';

/// Screen 39: Cashier home dashboard (`GET /api/cashier/dashboard`).
class CashierHomeScreen extends StatefulWidget {
  const CashierHomeScreen({super.key});

  @override
  State<CashierHomeScreen> createState() => _CashierHomeScreenState();
}

class _CashierHomeScreenState extends State<CashierHomeScreen> {
  CashierDashboard? _dashboard;
  bool _loading = true;
  bool _lookupBusy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final dashboard = await ApiService.getCashierDashboard();
      if (!mounted) return;
      setState(() => _dashboard = dashboard);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openScanner() async {
    await Navigator.pushNamed(
      context,
      AppRoutes.scanTicket,
      arguments: ScanTicketArgs.cashier(
        stationName: _dashboard?.stationName ?? ApiService.staffStation ?? '',
        windowLabel: _dashboard?.windowLabel ?? ApiService.staffWindow ?? '',
      ),
    );
    if (mounted) _load();
  }

  Future<void> _openManualLookup() async {
    await CashierNavigation.runManualLookup(
      context,
      fromScanner: false,
      onBusyChanged: (busy) {
        if (mounted) setState(() => _lookupBusy = busy);
      },
    );
    if (mounted) _load();
  }

  void _logout() {
    ApiService.clearToken();
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.staffLogin,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = _dashboard;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: CashierColors.bgColor,
        body: SafeArea(
          child: Stack(
            children: [
              RefreshIndicator(
                color: CashierColors.primaryRed,
                onRefresh: _load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  children: [
                    _buildHeader(dashboard),
                    const SizedBox(height: 16),
                    if (_loading && dashboard == null)
                      _buildLoadingCard()
                    else if (_error != null && dashboard == null)
                      _buildErrorCard(_error!)
                    else ...[
                      _buildStatsRow(dashboard ?? const CashierDashboard()),
                      const SizedBox(height: 14),
                      _buildQrCard(),
                      const SizedBox(height: 10),
                      _buildManualButton(),
                      const SizedBox(height: 20),
                      _buildRecentSection(
                        dashboard?.recentOperations ?? const [],
                      ),
                    ],
                  ],
                ),
              ),
              if (_lookupBusy)
                Container(
                  color: Colors.black26,
                  alignment: Alignment.center,
                  child: const CircularProgressIndicator(
                    color: CashierColors.primaryRed,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(CashierDashboard? dashboard) {
    final window = dashboard?.windowLabel.isNotEmpty == true
        ? dashboard!.windowLabel
        : (ApiService.staffWindow ?? '');
    final station = dashboard?.stationName.isNotEmpty == true
        ? dashboard!.stationName
        : (ApiService.staffStation ?? '');

    final windowText = window.isEmpty
        ? ''
        : (window.contains('شباك') ? window : 'شباك $window');
    final stationText = station.isEmpty
        ? ''
        : (station.contains('محطة') ? station : 'محطة $station');

    final parts = <String>[
      if (windowText.isNotEmpty) windowText,
      if (stationText.isNotEmpty) stationText,
    ];
    final title = parts.isEmpty ? 'شباك التذاكر' : parts.join(' · ');

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: CashierColors.navy,
            ),
          ),
        ),
        Container(
          width: 36,
          height: 36,
          decoration: const BoxDecoration(
            color: CashierColors.iconCircle,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            tooltip: 'تسجيل الخروج',
            onPressed: _logout,
            icon: const Icon(
              Icons.logout_rounded,
              color: CashierColors.navy,
              size: 18,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(CashierDashboard dashboard) {
    return Row(
      children: [
        Expanded(
          child: _buildKpiTile(
            value: '${dashboard.activatedToday}',
            label: 'تم تفعيلها اليوم',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildKpiTile(
            value: '${dashboard.pendingToday}',
            label: 'بانتظار التفعيل',
          ),
        ),
      ],
    );
  }

  Widget _buildKpiTile({required String value, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CashierColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: CashierColors.navy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: CashierColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQrCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      decoration: BoxDecoration(
        color: CashierColors.cardNavy,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.qr_code_scanner_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'امسح QR التذكرة',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'وجّه الكاميرا على تذكرة الراكب لتفعيلها',
            style: TextStyle(
              fontSize: 11,
              color: Color(0xFFB8C2D6),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _openScanner,
              style: ElevatedButton.styleFrom(
                backgroundColor: CashierColors.primaryRed,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'فتح الكاميرا',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManualButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _lookupBusy ? null : _openManualLookup,
        style: ElevatedButton.styleFrom(
          backgroundColor: CashierColors.iconCircle,
          foregroundColor: CashierColors.navy,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          'إدخال رقم الحجز يدوياً',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _buildRecentSection(List<CashierRecentOperation> operations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'آخر العمليات',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: CashierColors.navy,
          ),
        ),
        const SizedBox(height: 10),
        if (operations.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: CashierColors.border),
            ),
            child: const Text(
              'لا توجد عمليات تفعيل مسجلة في الوردية الحالية حتى الآن',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: CashierColors.mutedText),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: CashierColors.border),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: operations.length,
              separatorBuilder: (_, _) =>
                  const Divider(height: 1, color: CashierColors.border),
              itemBuilder: (_, index) {
                final op = operations[index];
                final sub = <String>[
                  if (op.trainNumber.isNotEmpty) 'قطر ${op.trainNumber}',
                  if (op.carriageNumber.isNotEmpty) 'عربة ${op.carriageNumber}',
                  if (op.seatNumber.isNotEmpty) 'كرسي ${op.seatNumber}',
                ].join(' · ');
                return ListTile(
                  title: Text(
                    op.passengerName.isEmpty ? 'راكب' : op.passengerName,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: CashierColors.navy,
                    ),
                  ),
                  subtitle: sub.isEmpty
                      ? null
                      : Text(
                          sub,
                          style: const TextStyle(
                            fontSize: 11,
                            color: CashierColors.mutedText,
                          ),
                        ),
                  trailing: op.time.isEmpty
                      ? null
                      : Text(
                          CashierFormatters.hhmm(op.time),
                          style: const TextStyle(
                            fontSize: 11,
                            color: CashierColors.mutedText,
                          ),
                        ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: CashierColors.border),
      ),
      child: const Center(
        child: CircularProgressIndicator(color: CashierColors.primaryRed),
      ),
    );
  }

  Widget _buildErrorCard(String message) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: CashierColors.border),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: CashierColors.primaryRed,
            size: 32,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: CashierColors.mutedText),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _load,
            child: const Text(
              'إعادة المحاولة',
              style: TextStyle(color: CashierColors.primaryRed),
            ),
          ),
        ],
      ),
    );
  }
}

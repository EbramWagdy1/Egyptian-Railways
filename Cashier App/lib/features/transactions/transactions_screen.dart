import 'dart:async';

import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/models.dart';
import '../../data/services/cashier_api_service.dart';
import '../home/home_screen.dart';
import '../booking/booking_screen.dart';
import '../activate_ticket/activate_ticket_screen.dart';
import '../shift_closing/shift_closing_screen.dart';
import '../cancel_refund/cancel_refund_screen.dart';
import 'transactions_widgets.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  int _filterIndex = 0;
  String _query = '';
  final CashierApiService _cashierApi = CashierApiService();
  List<TicketTransactionModel> _transactions = [];
  bool _isLoading = false;
  String? _loadError;
  int _loadRequestId = 0;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    final query = _query.trim();
    if (query.isNotEmpty && query.length < 2) {
      ++_loadRequestId;
      setState(() {
        _transactions = [];
        _isLoading = false;
        _loadError = 'أدخل حرفين على الأقل للبحث';
      });
      return;
    }
    final requestId = ++_loadRequestId;
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final items = await _cashierApi.transactions(
        search: query,
      );
      if (!mounted || requestId != _loadRequestId) return;
      setState(() {
        _transactions = TicketTransactionModel.latestPerTicket(
          items.whereType<Map>().map(
                (item) => TicketTransactionModel.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              ),
        );
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted || requestId != _loadRequestId) return;
      setState(() {
        _transactions = [];
        _loadError = error.toString();
        _isLoading = false;
      });
    }
  }

  List<TicketTransactionModel> get _filteredList {
    return _transactions.where((transaction) {
      return switch (_filterIndex) {
        1 => transaction.status == TicketStatusType.pending,
        2 => transaction.status == TicketStatusType.activated,
        3 => transaction.status == TicketStatusType.cancelled,
        _ => true,
      };
    }).toList();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = _filteredList;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 3,
        onTap: (i) {
          if (i == 3) return;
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
              Text(AppStrings.transactionsTitle,
                  style: AppFonts.sectionTitle.copyWith(fontSize: 24)),
              const Text(AppStrings.transactionsSubtitle,
                  style: AppFonts.subtitle),
              const SizedBox(height: 14),
              Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: AppColors.slateGray),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        onChanged: (v) {
                          setState(() => _query = v);
                          _searchDebounce?.cancel();
                          _searchDebounce = Timer(
                            const Duration(milliseconds: 350),
                            _loadTransactions,
                          );
                        },
                        style: AppFonts.bodyBold,
                        decoration: const InputDecoration(
                          hintText: AppStrings.searchPlaceholder,
                          hintStyle: AppFonts.bodyRegular,
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TransactionFilterBar(
                selectedIndex: _filterIndex,
                onSelect: (i) {
                  setState(() => _filterIndex = i);
                  _loadTransactions();
                },
              ),
              const SizedBox(height: 14),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _loadError != null
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text('تعذر تحميل المعاملات'),
                                    const SizedBox(height: 6),
                                    Text(
                                      _loadError!,
                                      textAlign: TextAlign.center,
                                    ),
                                    TextButton(
                                      onPressed: _loadTransactions,
                                      child: const Text('إعادة المحاولة'),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : list.isEmpty
                              ? const Center(
                                  child: Text(
                                      'لا توجد معاملات في الوردية الحالية'),
                                )
                              : ListView.separated(
                                  itemCount: list.length,
                                  separatorBuilder: (_, __) => const Divider(
                                    height: 1,
                                    color: AppColors.borderLight,
                                  ),
                                  itemBuilder: (context, index) {
                                    final transaction = list[index];
                                    return TransactionRowTile(
                                      item: transaction,
                                      onTap: transaction.status ==
                                              TicketStatusType.pending
                                          ? () async {
                                              final changed =
                                                  await Navigator.push<bool>(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      CancelRefundScreen(
                                                    initialReference:
                                                        transaction.ticketCode,
                                                    initialPrice:
                                                        transaction.price,
                                                  ),
                                                ),
                                              );
                                              if (changed == true) {
                                                _loadTransactions();
                                              }
                                            }
                                          : null,
                                    );
                                  },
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

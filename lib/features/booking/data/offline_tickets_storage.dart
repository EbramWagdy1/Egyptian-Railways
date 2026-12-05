import 'dart:convert';

import 'package:egyptianrailways/core/database/cache/cache_helper.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';

class OfflineTicketsStorage {
  OfflineTicketsStorage({required this.cacheHelper});

  final CacheHelper cacheHelper;

  static const String _storageKey = 'saved_offline_tickets_v1';

  List<TicketDetailsModel> getSavedTickets() {
    final raw = cacheHelper.getDataString(key: _storageKey);
    if (raw == null || raw.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => TicketDetailsModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveTicket(TicketDetailsModel ticket) => saveTickets([ticket]);

  Future<void> saveTickets(List<TicketDetailsModel> tickets) async {
    if (tickets.isEmpty) return;
    final current = List<TicketDetailsModel>.from(getSavedTickets());
    for (final ticket in tickets) {
      final idx = current.indexWhere((t) => t.storageKey == ticket.storageKey);
      if (idx >= 0) {
        current[idx] = ticket;
      } else {
        current.insert(0, ticket);
      }
    }
    await cacheHelper.saveData(
      key: _storageKey,
      value: jsonEncode(current.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> removeTicket(String storageKey) async {
    final current = List<TicketDetailsModel>.from(getSavedTickets())
      ..removeWhere((t) => t.storageKey == storageKey);
    await cacheHelper.saveData(
      key: _storageKey,
      value: jsonEncode(current.map((e) => e.toJson()).toList()),
    );
  }

  bool isTicketSaved(TicketDetailsModel ticket) {
    return getSavedTickets().any((t) => t.storageKey == ticket.storageKey);
  }
}

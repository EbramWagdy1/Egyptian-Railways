import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/features/booking/data/booking_dummy_data.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:flutter/foundation.dart';

class SavedPassengersStore extends ValueNotifier<List<PassengerModel>> {
  SavedPassengersStore()
      : super(List.unmodifiable([BookingDummyData.defaultPassenger]));

  static bool _isSamePassenger(PassengerModel a, PassengerModel b) {
    if (a.id != null && b.id != null && a.id!.isNotEmpty && a.id == b.id) {
      return true;
    }
    return a.fullName.trim().toLowerCase() == b.fullName.trim().toLowerCase() &&
        a.nationalId.trim() == b.nationalId.trim();
  }

  static PassengerModel buildOwnerPassenger(String fullName) {
    return PassengerModel(
      fullName: fullName.trim(),
      nationalId: BookingDummyData.defaultPassenger.nationalId,
      ticketType: AppStrings.passengerTypeRegular,
      relationship: AppStrings.relSelf,
    );
  }

  PassengerModel ensureAccountOwner(String fullName) {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) {
      return value.isNotEmpty ? value.first : BookingDummyData.defaultPassenger;
    }

    final current = List<PassengerModel>.from(value);
    final dummyName = BookingDummyData.defaultPassenger.fullName;
    if (current.isNotEmpty &&
        current.first.id == null &&
        current.first.fullName == dummyName &&
        trimmed != dummyName) {
      current.removeAt(0);
    }

    final existingIdx = current.indexWhere(
      (item) => item.fullName.trim().toLowerCase() == trimmed.toLowerCase(),
    );

    if (existingIdx >= 0) {
      final existing = current[existingIdx];
      if (existingIdx != 0) {
        current.removeAt(existingIdx);
        current.insert(0, existing);
        value = List.unmodifiable(current);
      }
      return existing;
    }

    final owner = buildOwnerPassenger(trimmed);
    current.insert(0, owner);
    value = List.unmodifiable(current);
    return owner;
  }

  void setDefaultPassengerName(String fullName) {
    ensureAccountOwner(fullName);
  }

  void setPassengers(
    List<PassengerModel> passengers, {
    String? accountOwnerName,
  }) {
    final next = <PassengerModel>[];

    final trimmedOwner = accountOwnerName?.trim() ?? '';
    if (trimmedOwner.isNotEmpty) {
      next.add(buildOwnerPassenger(trimmedOwner));
    } else if (value.isNotEmpty &&
        value.first.relationship == AppStrings.relSelf) {
      next.add(value.first);
    }

    for (final p in passengers) {
      final alreadyIdx = next.indexWhere(
        (existing) =>
            _isSamePassenger(existing, p) ||
            (trimmedOwner.isNotEmpty &&
                existing.fullName.trim().toLowerCase() ==
                    p.fullName.trim().toLowerCase() &&
                existing.relationship == AppStrings.relSelf),
      );
      if (alreadyIdx >= 0) {
        next[alreadyIdx] = p;
      } else {
        next.add(p);
      }
    }

    if (next.isEmpty) return;
    value = List.unmodifiable(next);
  }

  void addPassenger(PassengerModel passenger) {
    final current = List<PassengerModel>.from(value);
    final existingIndex = current.indexWhere(
      (item) => _isSamePassenger(item, passenger),
    );
    if (existingIndex >= 0) {
      current[existingIndex] = passenger;
    } else {
      current.add(passenger);
    }
    value = List.unmodifiable(current);
  }

  void removePassengerById(String id) {
    final trimmed = id.trim();
    if (trimmed.isEmpty) return;
    final updated = value.where((item) => item.id != trimmed).toList();
    if (updated.length == value.length) return;
    value = List.unmodifiable(updated);
  }
}

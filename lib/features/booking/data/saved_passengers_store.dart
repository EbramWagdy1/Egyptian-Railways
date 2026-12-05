import 'package:egyptianrailways/features/booking/data/booking_dummy_data.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:flutter/foundation.dart';

class SavedPassengersStore extends ValueNotifier<List<PassengerModel>> {
  SavedPassengersStore()
      : super(List.unmodifiable([BookingDummyData.defaultPassenger]));

  void setDefaultPassengerName(String fullName) {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return;
    final current = List<PassengerModel>.from(value);
    var changed = false;
    if (current.isEmpty) {
      current.add(
        PassengerModel(
          fullName: trimmed,
          nationalId: BookingDummyData.defaultPassenger.nationalId,
          ticketType: BookingDummyData.defaultPassenger.ticketType,
          relationship: BookingDummyData.defaultPassenger.relationship,
        ),
      );
      changed = true;
    } else if (current.first.fullName ==
            BookingDummyData.defaultPassenger.fullName &&
        trimmed != BookingDummyData.defaultPassenger.fullName) {
      current[0] = PassengerModel(
        id: current[0].id,
        fullName: trimmed,
        nationalId: current[0].nationalId,
        ticketType: current[0].ticketType,
        relationship: current[0].relationship,
      );
      changed = true;
    }
    if (changed) {
      value = List.unmodifiable(current);
    }
  }

  void setPassengers(List<PassengerModel> passengers) {
    if (passengers.isEmpty) return;
    value = List.unmodifiable(passengers);
  }

  void addPassenger(PassengerModel passenger) {
    final current = List<PassengerModel>.from(value);
    final existingIndex = current.indexWhere(
      (item) =>
          (item.id != null && item.id == passenger.id) ||
          (item.fullName == passenger.fullName &&
              item.nationalId == passenger.nationalId),
    );
    if (existingIndex >= 0) {
      current[existingIndex] = passenger;
    } else {
      current.add(passenger);
    }
    value = List.unmodifiable(current);
  }
}

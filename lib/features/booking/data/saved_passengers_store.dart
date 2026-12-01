import 'package:egyptianrailways/features/booking/data/booking_dummy_data.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:flutter/foundation.dart';

class SavedPassengersStore extends ValueNotifier<List<PassengerModel>> {
  SavedPassengersStore()
      : super(List.unmodifiable([BookingDummyData.defaultPassenger]));

  void addPassenger(PassengerModel passenger) {
    final current = List<PassengerModel>.from(value);
    final existingIndex = current.indexWhere(
      (item) =>
          item.fullName == passenger.fullName &&
          item.nationalId == passenger.nationalId,
    );
    if (existingIndex >= 0) {
      current[existingIndex] = passenger;
    } else {
      current.add(passenger);
    }
    value = List.unmodifiable(current);
  }
}

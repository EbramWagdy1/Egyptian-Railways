import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/features/booking/data/saved_passengers_store.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('setPassengers keeps account owner alongside remote passengers', () {
    final store = SavedPassengersStore();
    store.ensureAccountOwner('محمد احمد');

    store.setPassengers([
      PassengerModel(
        id: 'p-1',
        fullName: 'ebram',
        nationalId: '29905121801234',
        ticketType: AppStrings.passengerTypeRegular,
        relationship: AppStrings.relFamilyFriend,
      ),
    ], accountOwnerName: 'محمد احمد');

    expect(store.value.length, 2);
    expect(store.value.first.fullName, 'محمد احمد');
    expect(store.value.first.relationship, AppStrings.relSelf);
    expect(store.value.first.nationalId.length, 14);
    expect(store.value[1].fullName, 'ebram');
  });

  test('removePassengerById removes matching saved passenger only', () {
    final store = SavedPassengersStore();
    store.ensureAccountOwner('محمد احمد');
    store.addPassenger(
      PassengerModel(
        id: 'p-1',
        fullName: 'ebram',
        nationalId: '29905121801234',
        ticketType: AppStrings.passengerTypeRegular,
        relationship: AppStrings.relFamilyFriend,
      ),
    );

    store.removePassengerById('p-1');

    expect(store.value.length, 1);
    expect(store.value.first.fullName, 'محمد احمد');
  });
}

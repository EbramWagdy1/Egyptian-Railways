import 'package:egyptianrailways/features/seat_selection/model/seat_selection_model.dart';

sealed class SeatSelectionState {
  const SeatSelectionState();
}

final class SeatSelectionInitial extends SeatSelectionState {
  const SeatSelectionInitial();
}

final class SeatSelectionLoading extends SeatSelectionState {
  const SeatSelectionLoading();
}

final class SeatSelectionLoaded extends SeatSelectionState {
  const SeatSelectionLoaded({
    required this.carriages,
    required this.selectedCarriage,
    required this.seats,
    this.isLoadingSeats = false,
    this.seatsErrorMessage,
    this.isBooking = false,
    this.bookingErrorMessage,
    this.confirmedBooking,
  });

  final List<CarriageModel> carriages;
  final int selectedCarriage;
  final List<SeatModel> seats;
  final bool isLoadingSeats;
  final String? seatsErrorMessage;
  final bool isBooking;
  final String? bookingErrorMessage;
  final BookingConfirmationResult? confirmedBooking;

  SeatSelectionLoaded copyWith({
    List<CarriageModel>? carriages,
    int? selectedCarriage,
    List<SeatModel>? seats,
    bool? isLoadingSeats,
    String? seatsErrorMessage,
    bool clearSeatsError = false,
    bool? isBooking,
    String? bookingErrorMessage,
    bool clearBookingError = false,
    BookingConfirmationResult? confirmedBooking,
    bool clearConfirmedBooking = false,
  }) {
    return SeatSelectionLoaded(
      carriages: carriages ?? this.carriages,
      selectedCarriage: selectedCarriage ?? this.selectedCarriage,
      seats: seats ?? this.seats,
      isLoadingSeats: isLoadingSeats ?? this.isLoadingSeats,
      seatsErrorMessage: clearSeatsError
          ? null
          : (seatsErrorMessage ?? this.seatsErrorMessage),
      isBooking: isBooking ?? this.isBooking,
      bookingErrorMessage: clearBookingError
          ? null
          : (bookingErrorMessage ?? this.bookingErrorMessage),
      confirmedBooking: clearConfirmedBooking
          ? null
          : (confirmedBooking ?? this.confirmedBooking),
    );
  }
}

final class SeatSelectionError extends SeatSelectionState {
  const SeatSelectionError({required this.message});

  final String message;
}

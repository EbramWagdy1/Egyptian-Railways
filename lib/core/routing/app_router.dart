import 'package:egyptianrailways/core/routing/app_routes.dart';
import 'package:egyptianrailways/core/services/service_locator.dart';
import 'package:egyptianrailways/core/widgets/main_shell_view.dart';
import 'package:egyptianrailways/features/account/view/account_view.dart';
import 'package:egyptianrailways/features/account/view/complaints_view.dart';
import 'package:egyptianrailways/features/account/view/settings_view.dart';
import 'package:egyptianrailways/features/auth/model/auth_models.dart';
import 'package:egyptianrailways/features/auth/view/forgot_password_view.dart';
import 'package:egyptianrailways/features/auth/view/login_view.dart';
import 'package:egyptianrailways/features/auth/view/new_password_view.dart';
import 'package:egyptianrailways/features/auth/view/otp_verification_view.dart';
import 'package:egyptianrailways/features/auth/view/reset_code_view.dart';
import 'package:egyptianrailways/features/auth/view/signup_view.dart';
import 'package:egyptianrailways/features/booking/data/booking_dummy_data.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:egyptianrailways/features/booking/view/add_passenger_view.dart';
import 'package:egyptianrailways/features/booking/view/booking_confirmed_view.dart';
import 'package:egyptianrailways/features/booking/view/cancel_ticket_view.dart';
import 'package:egyptianrailways/features/booking/view/saved_tickets_view.dart';
import 'package:egyptianrailways/features/booking/view/ticket_cancelled_view.dart';
import 'package:egyptianrailways/features/booking/view/ticket_view.dart';
import 'package:egyptianrailways/features/home/model/home_trip_model.dart';
import 'package:egyptianrailways/features/home/view/home_view.dart';
import 'package:egyptianrailways/features/home/view/select_date_view.dart';
import 'package:egyptianrailways/features/home/view/select_station_view.dart';
import 'package:egyptianrailways/features/home/view_model/home_cubit.dart';
import 'package:egyptianrailways/features/home/view_model/stations_cubit.dart';
import 'package:egyptianrailways/features/live_tracking/view/live_tracking_view.dart';
import 'package:egyptianrailways/features/live_tracking/view_model/live_tracking_cubit.dart';
import 'package:egyptianrailways/features/my_trips/model/my_trip_model.dart';
import 'package:egyptianrailways/features/my_trips/view/my_trips_view.dart';
import 'package:egyptianrailways/features/my_trips/view/rate_trip_view.dart';
import 'package:egyptianrailways/features/onboarding/view/on_boarding_view.dart';
import 'package:egyptianrailways/features/results/model/train_result_model.dart';
import 'package:egyptianrailways/features/results/view/results_view.dart';
import 'package:egyptianrailways/features/results/view_model/results_cubit.dart';
import 'package:egyptianrailways/features/seat_selection/model/seat_selection_model.dart';
import 'package:egyptianrailways/features/seat_selection/view/seat_selection_view.dart';
import 'package:egyptianrailways/features/seat_selection/view_model/seat_selection_cubit.dart';
import 'package:egyptianrailways/features/splash/view/splach_view.dart';
import 'package:egyptianrailways/features/stations/view/stations_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplachView(),
      ),
      GoRoute(
        path: AppRoutes.onBoarding,
        builder: (context, state) => const OnBoardingview(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginView(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (context, state) => const SignupView(),
      ),
      GoRoute(
        path: AppRoutes.otpVerification,
        builder: (context, state) => OtpVerificationView(
          args: state.extra as OtpVerificationArgs?,
        ),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordView(),
      ),
      GoRoute(
        path: AppRoutes.resetCode,
        builder: (context, state) => ResetCodeView(
          args: state.extra as OtpVerificationArgs?,
        ),
      ),
      GoRoute(
        path: AppRoutes.newPassword,
        builder: (context, state) => NewPasswordView(
          args: state.extra as ResetPasswordArgs?,
        ),
      ),
      GoRoute(
        path: AppRoutes.selectStation,
        builder: (context, state) => BlocProvider(
          create: (_) => getIt<StationsCubit>()..loadStations(),
          child: SelectStationView(
            selectedStation: state.extra as String?,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.selectDate,
        builder: (context, state) => SelectDateView(
          args: state.extra as SelectDateArgs,
        ),
      ),
      GoRoute(
        path: AppRoutes.results,
        builder: (context, state) {
          final args = state.extra as ResultsArgs;
          return BlocProvider(
            create: (_) => getIt<ResultsCubit>()..searchTrips(args: args),
            child: ResultsView(args: args),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.seatSelection,
        builder: (context, state) {
          final args = state.extra as SeatSelectionArgs;
          return BlocProvider(
            create: (_) => getIt<SeatSelectionCubit>()..loadInitial(args),
            child: SeatSelectionView(args: args),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.rateTrip,
        builder: (context, state) => RateTripView(
          trip: state.extra as MyTripModel,
        ),
      ),
      GoRoute(
        path: AppRoutes.stations,
        builder: (context, state) => const StationsView(),
      ),
      GoRoute(
        path: AppRoutes.addPassenger,
        builder: (context, state) => AddPassengerView(
          initialPassenger: state.extra as PassengerModel?,
        ),
      ),
      GoRoute(
        path: AppRoutes.bookingConfirmed,
        builder: (context, state) {
          final extra = state.extra;
          if (extra is BookingConfirmedArgs) {
            return BookingConfirmedView(tickets: extra.tickets);
          }
          return BookingConfirmedView(
            tickets: [extra as TicketDetailsModel],
          );
        },
      ),
      GoRoute(
        path: AppRoutes.ticket,
        builder: (context, state) {
          final extra = state.extra;
          if (extra is TicketViewArgs) {
            return TicketView(
              ticket: extra.ticket,
              ticketId: extra.ticketId,
              isOfflineMode: extra.isOfflineMode,
            );
          }
          if (extra is TicketDetailsModel) {
            return TicketView(ticket: extra, ticketId: extra.ticketId);
          }
          return TicketView(ticket: BookingDummyData.sampleTicket);
        },
      ),
      GoRoute(
        path: AppRoutes.savedTickets,
        builder: (context, state) => const SavedTicketsView(),
      ),
      GoRoute(
        path: AppRoutes.cancelTicket,
        builder: (context, state) => CancelTicketView(
          ticket: (state.extra as TicketDetailsModel?) ??
              BookingDummyData.sampleTicket,
        ),
      ),
      GoRoute(
        path: AppRoutes.ticketCancelled,
        builder: (context, state) => TicketCancelledView(
          ticket: (state.extra as TicketDetailsModel?) ??
              BookingDummyData.sampleTicket,
        ),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsView(),
      ),
      GoRoute(
        path: AppRoutes.complaints,
        builder: (context, state) => const ComplaintsView(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellView(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => BlocProvider.value(
                  value: getIt<HomeCubit>()..loadHome(),
                  child: const HomeView(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.trips,
                builder: (context, state) => const MyTripsView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.track,
                builder: (context, state) => BlocProvider.value(
                  value: getIt<LiveTrackingCubit>()..loadBookedTrains(),
                  child: const LiveTrackingView(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.account,
                builder: (context, state) => const AccountView(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

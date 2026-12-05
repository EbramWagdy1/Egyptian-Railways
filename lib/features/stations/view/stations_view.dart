import 'package:egyptianrailways/core/services/service_locator.dart';
import 'package:egyptianrailways/core/utils/app_assets.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/core/widgets/custom_text_field.dart';
import 'package:egyptianrailways/features/stations/view/widgets/station_departures_sheet.dart';
import 'package:egyptianrailways/features/stations/view/widgets/station_directory_card.dart';
import 'package:egyptianrailways/features/stations/view/widgets/stations_filter_chips.dart';
import 'package:egyptianrailways/features/stations/view/widgets/stations_top_bar.dart';
import 'package:egyptianrailways/features/stations/view_model/stations_directory_cubit.dart';
import 'package:egyptianrailways/features/stations/view_model/stations_directory_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class StationsView extends StatelessWidget {
  const StationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<StationsDirectoryCubit>()..loadStations(),
      child: const _StationsViewBody(),
    );
  }
}

class _StationsViewBody extends StatefulWidget {
  const _StationsViewBody();

  @override
  State<_StationsViewBody> createState() => _StationsViewBodyState();
}

class _StationsViewBodyState extends State<_StationsViewBody> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StationsDirectoryCubit>();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StationsTopBar(onBackTap: () => context.pop()),
              Expanded(
                child:
                    BlocBuilder<StationsDirectoryCubit, StationsDirectoryState>(
                  builder: (context, state) {
                    return RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: cubit.refresh,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(12, 6, 12, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            CustomTextField(
                              controller: _searchController,
                              hintText: AppStrings.searchStationHint,
                              showShadow: true,
                              prefixIcon: SizedBox(
                                width: 42,
                                child: Center(
                                  child: SvgPicture.asset(
                                    AppAssets.iconSearch,
                                    width: 18,
                                    height: 18,
                                    colorFilter: const ColorFilter.mode(
                                      AppColors.textMuted,
                                      BlendMode.srcIn,
                                    ),
                                  ),
                                ),
                              ),
                              onChanged: cubit.onSearchChanged,
                            ),
                            const SizedBox(height: 12),
                            StationsFilterChips(
                              selectedArea: state.selectedArea,
                              onAreaChanged: cubit.onAreaChanged,
                            ),
                            const SizedBox(height: 12),
                            if (state.isLoading && state.stations.isNotEmpty)
                              const Padding(
                                padding: EdgeInsets.only(bottom: 10),
                                child: LinearProgressIndicator(
                                  minHeight: 2,
                                  color: AppColors.primary,
                                  backgroundColor: AppColors.line,
                                ),
                              ),
                            _buildStationsBody(context, cubit, state),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStationsBody(
    BuildContext context,
    StationsDirectoryCubit cubit,
    StationsDirectoryState state,
  ) {
    if (state.isLoading && state.stations.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (state.errorMessage != null && state.stations.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              state.errorMessage!,
              textAlign: TextAlign.center,
              style: AppTextStyle.body,
            ),
            const SizedBox(height: 14),
            CustomButton(
              text: AppStrings.retryConnection,
              width: 170,
              height: 44,
              onPressed: () => cubit.loadStations(),
            ),
          ],
        ),
      );
    }

    return StationDirectoryCard(
      stations: state.stations,
      onStationTap: (station) => showStationDeparturesSheet(
        context,
        station: station,
        cubit: cubit,
      ),
    );
  }
}

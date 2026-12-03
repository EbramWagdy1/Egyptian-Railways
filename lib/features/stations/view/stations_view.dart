import 'package:egyptianrailways/core/utils/app_assets.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/widgets/custom_text_field.dart';
import 'package:egyptianrailways/features/stations/data/stations_dummy_data.dart';
import 'package:egyptianrailways/features/stations/model/station_directory_model.dart';
import 'package:egyptianrailways/features/stations/view/widgets/station_directory_card.dart';
import 'package:egyptianrailways/features/stations/view/widgets/stations_filter_chips.dart';
import 'package:egyptianrailways/features/stations/view/widgets/stations_top_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class StationsView extends StatefulWidget {
  const StationsView({super.key});

  @override
  State<StationsView> createState() => _StationsViewState();
}

class _StationsViewState extends State<StationsView> {
  final TextEditingController _searchController = TextEditingController();
  StationFilterArea _selectedArea = StationFilterArea.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<StationDirectoryModel> get _filteredStations {
    final trimmed = _query.trim();
    return StationsDummyData.stations.where((station) {
      final matchesArea = _selectedArea == StationFilterArea.all ||
          station.area == _selectedArea;
      final matchesQuery = trimmed.isEmpty ||
          station.name.contains(trimmed) ||
          station.shortName.contains(trimmed) ||
          station.cityAndAmenities.contains(trimmed);
      return matchesArea && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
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
                child: SingleChildScrollView(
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
                        onChanged: (value) {
                          setState(() {
                            _query = value;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      StationsFilterChips(
                        selectedArea: _selectedArea,
                        onAreaChanged: (area) {
                          setState(() {
                            _selectedArea = area;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      StationDirectoryCard(stations: _filteredStations),
                    ],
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

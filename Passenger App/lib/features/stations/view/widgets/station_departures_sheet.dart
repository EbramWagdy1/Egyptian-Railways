import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/core/localization/app_l10n.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/features/stations/model/station_directory_model.dart';
import 'package:egyptianrailways/features/stations/view_model/stations_directory_cubit.dart';
import 'package:flutter/material.dart';

enum _DeparturesMode { next, today, tomorrow, customDate }

Future<void> showStationDeparturesSheet(
  BuildContext context, {
  required StationDirectoryModel station,
  required StationsDirectoryCubit cubit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => _StationDeparturesSheet(
      station: station,
      cubit: cubit,
    ),
  );
}

class _StationDeparturesSheet extends StatefulWidget {
  const _StationDeparturesSheet({
    required this.station,
    required this.cubit,
  });

  final StationDirectoryModel station;
  final StationsDirectoryCubit cubit;

  @override
  State<_StationDeparturesSheet> createState() =>
      _StationDeparturesSheetState();
}

class _StationDeparturesSheetState extends State<_StationDeparturesSheet> {
  _DeparturesMode _mode = _DeparturesMode.next;
  DateTime _customDate = DateTime.now();
  bool _isLoading = true;
  String? _errorMessage;
  List<StationDepartureModel> _departures = const [];
  int _loadToken = 0;

  @override
  void initState() {
    super.initState();
    _mode = widget.cubit.shouldOpenTomorrowTab(widget.station.id)
        ? _DeparturesMode.tomorrow
        : _DeparturesMode.next;
    _loadDepartures();
  }

  Future<void> _loadDepartures({bool forceRefresh = false}) async {
    final token = ++_loadToken;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final List<StationDepartureModel> items;
      switch (_mode) {
        case _DeparturesMode.next:
          items = await widget.cubit.getNextDepartures(
            widget.station.id,
            forceRefresh: forceRefresh,
          );
          break;
        case _DeparturesMode.today:
          items = await widget.cubit.getDeparturesByDate(
            stationId: widget.station.id,
            date: DateTime.now(),
          );
          break;
        case _DeparturesMode.tomorrow:
          items = await widget.cubit.getDeparturesByDate(
            stationId: widget.station.id,
            date: DateTime.now().add(const Duration(days: 1)),
          );
          break;
        case _DeparturesMode.customDate:
          items = await widget.cubit.getDeparturesByDate(
            stationId: widget.station.id,
            date: _customDate,
          );
          break;
      }

      if (!mounted || token != _loadToken) return;
      setState(() {
        _departures = items;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted || token != _loadToken) return;
      setState(() {
        _errorMessage = ApiErrorHandler.parseError(error);
        _isLoading = false;
      });
    }
  }

  Future<void> _pickCustomDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _customDate,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 90)),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _customDate = picked;
      _mode = _DeparturesMode.customDate;
    });
    _loadDepartures();
  }

  String _formatDateLabel(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year/$month/$day';
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.78;

    return Material(
      color: AppColors.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 36,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.line,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.station.name,
                                  style: AppTextStyle.h4,
                                ),
                                if (widget.station.subtitle.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    '${AppStrings.stationDeparturesTitle} · ${widget.station.subtitle}',
                                    style: AppTextStyle.caption,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _ModeChip(
                              label: AppStrings.nextDeparturesTab,
                              isSelected: _mode == _DeparturesMode.next,
                              onTap: () {
                                if (_mode == _DeparturesMode.next) return;
                                setState(() => _mode = _DeparturesMode.next);
                                _loadDepartures();
                              },
                            ),
                            const SizedBox(width: 8),
                            _ModeChip(
                              label: AppStrings.todayDeparturesTab,
                              isSelected: _mode == _DeparturesMode.today,
                              onTap: () {
                                if (_mode == _DeparturesMode.today) return;
                                setState(() => _mode = _DeparturesMode.today);
                                _loadDepartures();
                              },
                            ),
                            const SizedBox(width: 8),
                            _ModeChip(
                              label: AppStrings.tomorrowDeparturesTab,
                              isSelected: _mode == _DeparturesMode.tomorrow,
                              onTap: () {
                                if (_mode == _DeparturesMode.tomorrow) return;
                                setState(
                                    () => _mode = _DeparturesMode.tomorrow);
                                _loadDepartures();
                              },
                            ),
                            const SizedBox(width: 8),
                            _ModeChip(
                              label: _mode == _DeparturesMode.customDate
                                  ? _formatDateLabel(_customDate)
                                  : AppStrings.pickDateTab,
                              isSelected: _mode == _DeparturesMode.customDate,
                              onTap: _pickCustomDate,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1, color: AppColors.line),
                    ],
                  ),
                ),
                Flexible(
                  child: _buildBody(),
                ),
              ],
            ),
          ),
        ),
      );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (_errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: AppTextStyle.body,
            ),
            const SizedBox(height: 14),
            CustomButton(
              text: AppStrings.retryConnection,
              width: 170,
              height: 44,
              onPressed: () => _loadDepartures(forceRefresh: true),
            ),
          ],
        ),
      );
    }

    if (_departures.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.train_outlined,
              size: 40,
              color: AppColors.textHint,
            ),
            const SizedBox(height: 10),
            Text(
              AppStrings.noDeparturesFound,
              textAlign: TextAlign.center,
              style: AppTextStyle.small,
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      itemCount: _departures.length,
      separatorBuilder: (_, _) => const Divider(
        height: 1,
        thickness: 1,
        color: AppColors.line,
      ),
      itemBuilder: (context, index) {
        final dep = _departures[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.sky,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  AppStrings.trainNumber(dep.trainNumber),
                  style: AppTextStyle.captionBold.copyWith(
                    color: AppColors.ink,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  AppStrings.destinationTo(
                    AppL10n.localizeStation(dep.destination),
                  ),
                  style: AppTextStyle.bodySemiBold,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                dep.formattedTime,
                style: AppTextStyle.sectionTitle,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.ink : AppColors.sky,
      borderRadius: BorderRadius.circular(99),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Text(
            label,
            style: AppTextStyle.captionSemiBold.copyWith(
              color: isSelected ? AppColors.textOnDark : AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

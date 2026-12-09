import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/features/live_tracking/model/live_tracking_model.dart';
import 'package:flutter/material.dart';

class ManualReportResult {
  const ManualReportResult({
    this.stationId,
    this.stationName,
    required this.status,
    this.delayMinutes,
    this.note,
  });

  final String? stationId;
  final String? stationName;
  final String status;
  final int? delayMinutes;
  final String? note;
}

class ManualReportBottomSheet extends StatefulWidget {
  const ManualReportBottomSheet({
    super.key,
    required this.stations,
  });

  final List<TrackingStationModel> stations;

  static Future<ManualReportResult?> show(
    BuildContext context, {
    required List<TrackingStationModel> stations,
  }) {
    return showModalBottomSheet<ManualReportResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ManualReportBottomSheet(stations: stations),
    );
  }

  @override
  State<ManualReportBottomSheet> createState() =>
      _ManualReportBottomSheetState();
}

class _ManualReportBottomSheetState extends State<ManualReportBottomSheet> {
  TrackingStationModel? _selectedStation;
  String _status = 'on_time';
  int _delayMinutes = 15;
  final TextEditingController _noteController = TextEditingController();

  static List<({String key, String label})> get _statusOptions => [
        (key: 'on_time', label: AppStrings.onTime),
        (key: 'delayed', label: AppStrings.trainDelayed),
        (key: 'stopped', label: AppStrings.trainStopped),
      ];

  static const _delayOptions = [10, 15, 30, 45, 60];

  @override
  void initState() {
    super.initState();
    for (final s in widget.stations) {
      if (s.status == TrackingStationStatus.current) {
        _selectedStation = s;
        break;
      }
    }
    _selectedStation ??=
        widget.stations.isNotEmpty ? widget.stations.first : null;
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.line,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                AppStrings.manualReportSheetTitle,
                style: AppTextStyle.h3,
              ),
              const SizedBox(height: 4),
              Text(
                AppStrings.manualReportSheetSubtitle,
                style: AppTextStyle.caption.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
              if (widget.stations.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  AppStrings.currentOrNearestStation,
                  style: AppTextStyle.bodySemiBold,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: widget.stations.map((station) {
                    final selected = _selectedStation?.name == station.name;
                    return ChoiceChip(
                      label: Text(station.name),
                      selected: selected,
                      onSelected: (_) {
                        setState(() => _selectedStation = station);
                      },
                      selectedColor: AppColors.darkCard,
                      backgroundColor: AppColors.background,
                      labelStyle: AppTextStyle.captionBold.copyWith(
                        color: selected
                            ? AppColors.textOnDark
                            : AppColors.textPrimary,
                      ),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 14),
              Text(
                AppStrings.trainConditionLabel,
                style: AppTextStyle.bodySemiBold,
              ),
              const SizedBox(height: 8),
              Row(
                children: _statusOptions.map((option) {
                  final selected = _status == option.key;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Material(
                        color: selected ? AppColors.darkCard : AppColors.background,
                        borderRadius: BorderRadius.circular(10),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => setState(() => _status = option.key),
                          child: Container(
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: selected
                                    ? AppColors.darkCard
                                    : AppColors.line,
                              ),
                            ),
                            child: Text(
                              option.label,
                              style: AppTextStyle.captionBold.copyWith(
                                color: selected
                                    ? AppColors.textOnDark
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              if (_status == 'delayed') ...[
                const SizedBox(height: 12),
                Text(
                  AppStrings.approxDelayDuration,
                  style: AppTextStyle.captionBold,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _delayOptions.map((mins) {
                    final selected = _delayMinutes == mins;
                    return ChoiceChip(
                      label: Text(AppStrings.minutesCount(mins)),
                      selected: selected,
                      onSelected: (_) => setState(() => _delayMinutes = mins),
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.background,
                      labelStyle: AppTextStyle.captionBold.copyWith(
                        color: selected
                            ? AppColors.textOnDark
                            : AppColors.textPrimary,
                      ),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 14),
              TextField(
                controller: _noteController,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: AppStrings.optionalNoteHint,
                  hintStyle: AppTextStyle.caption.copyWith(
                    color: AppColors.textHint,
                  ),
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              CustomButton(
                text: AppStrings.submitReport,
                onPressed: () {
                  Navigator.of(context).pop(
                    ManualReportResult(
                      stationId: _selectedStation?.stationId,
                      stationName: _selectedStation?.name,
                      status: _status,
                      delayMinutes: _status == 'delayed' ? _delayMinutes : null,
                      note: _noteController.text.trim(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      );
  }
}

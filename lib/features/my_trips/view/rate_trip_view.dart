import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/core/services/service_locator.dart';
import 'package:egyptianrailways/core/utils/app_assets.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/core/widgets/custom_circle_icon_button.dart';
import 'package:egyptianrailways/features/my_trips/data/tickets_repository.dart';
import 'package:egyptianrailways/features/my_trips/model/my_trip_model.dart';
import 'package:egyptianrailways/features/my_trips/view/widgets/rate_trip_notes_field.dart';
import 'package:egyptianrailways/features/my_trips/view/widgets/rate_trip_stars_card.dart';
import 'package:egyptianrailways/features/my_trips/view/widgets/rate_trip_summary_card.dart';
import 'package:egyptianrailways/features/my_trips/view/widgets/rate_trip_tags_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RateTripView extends StatefulWidget {
  const RateTripView({
    super.key,
    required this.trip,
    this.rewardPoints = 5,
  });

  final MyTripModel trip;
  final int rewardPoints;

  @override
  State<RateTripView> createState() => _RateTripViewState();
}

class _RateTripViewState extends State<RateTripView> {
  int _rating = 4;
  final Set<String> _selectedTags = {};
  final TextEditingController _notesController = TextEditingController();
  bool _isSubmitting = false;

  static const Map<String, String> _tagToApiEnum = {
    'راحة الكراسي': 'ComfortableSeats',
    'Comfortable seats': 'ComfortableSeats',
    'الالتزام بالمواعيد': 'OnTime',
    'Punctuality': 'OnTime',
    'نظافة العربة': 'CarriageCleanliness',
    'Carriage cleanliness': 'CarriageCleanliness',
    'سهولة الحجز': 'EasyBooking',
    'Easy booking': 'EasyBooking',
    'معاملة الموظفين': 'StaffBehaviour',
    'Staff behaviour': 'StaffBehaviour',
    'التكييف': 'AirConditioning',
    'Air conditioning': 'AirConditioning',
  };

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitRating() async {
    if (_rating <= 0 || _isSubmitting) return;
    if (widget.trip.ticketId.isEmpty) {
      context.pop(_rating);
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final apiTags = _selectedTags
          .map((t) => _tagToApiEnum[t] ?? t)
          .toList();
      await getIt<TicketsRepository>().submitTicketRating(
        ticketId: widget.trip.ticketId,
        stars: _rating,
        tags: apiTags,
        comment: _notesController.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(AppStrings.ratingSubmittedSuccess),
            backgroundColor: AppColors.success,
          ),
        );
      context.pop(_rating);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(ApiErrorHandler.parseError(error)),
            backgroundColor: AppColors.error,
          ),
        );
    }
  }

  void _toggleTag(String tag) {
    setState(() {
      if (_selectedTags.contains(tag)) {
        _selectedTags.remove(tag);
      } else {
        _selectedTags.add(tag);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    CustomCircleIconButton(
                      assetPath: AppAssets.iconBack,
                      backgroundColor: AppColors.sky,
                      iconColor: AppColors.ink,
                      onTap: () => context.pop(),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      AppStrings.rateTripTitle,
                      style: AppTextStyle.h3,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      RateTripSummaryCard(trip: widget.trip),
                      const SizedBox(height: 12),
                      RateTripStarsCard(
                        rating: _rating,
                        onRatingChanged: (value) {
                          setState(() {
                            _rating = value;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      RateTripTagsCard(
                        tags: AppStrings.rateTripTags,
                        selectedTags: _selectedTags,
                        onTagToggled: _toggleTag,
                      ),
                      const SizedBox(height: 14),
                      RateTripNotesField(controller: _notesController),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CustomButton(
                      text: AppStrings.submitRating(widget.rewardPoints),
                      height: 50,
                      borderRadius: 14,
                      fontSize: 15,
                      isLoading: _isSubmitting,
                      onPressed: _rating > 0 ? _submitRating : null,
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: GestureDetector(
                        onTap: () => context.pop(),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            AppStrings.skip,
                            style: AppTextStyle.bodySemiBold.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
  }
}

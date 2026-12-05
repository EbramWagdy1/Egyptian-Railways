import 'package:egyptianrailways/core/services/service_locator.dart';
import 'package:egyptianrailways/core/utils/app_assets.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_button.dart';
import 'package:egyptianrailways/core/widgets/custom_circle_icon_button.dart';
import 'package:egyptianrailways/core/widgets/custom_text_field.dart';
import 'package:egyptianrailways/features/account/view/widgets/complaint_card.dart';
import 'package:egyptianrailways/features/account/view_model/complaints_cubit.dart';
import 'package:egyptianrailways/features/account/view_model/complaints_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ComplaintsView extends StatelessWidget {
  const ComplaintsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ComplaintsCubit>()..loadComplaints(),
      child: const _ComplaintsViewBody(),
    );
  }
}

class _ComplaintsViewBody extends StatefulWidget {
  const _ComplaintsViewBody();

  @override
  State<_ComplaintsViewBody> createState() => _ComplaintsViewBodyState();
}

class _ComplaintsViewBodyState extends State<_ComplaintsViewBody> {
  static const List<({String apiValue, String label})> _complaintTypes = [
    (apiValue: 'Suggestion', label: AppStrings.complaintTypeSuggestion),
    (apiValue: 'Complaint', label: AppStrings.complaintTypeComplaint),
  ];

  final _formKey = GlobalKey<FormState>();
  final _messageController = TextEditingController();
  String _selectedType = _complaintTypes.first.apiValue;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    context.read<ComplaintsCubit>().submitComplaint(
          type: _selectedType,
          message: _messageController.text,
        );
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
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        AppStrings.suggestionsComplaints,
                        style: AppTextStyle.h3,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: BlocConsumer<ComplaintsCubit, ComplaintsState>(
                  listener: (context, state) {
                    if (state.submitSuccess) {
                      _messageController.clear();
                      FocusScope.of(context).unfocus();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(AppStrings.complaintSubmittedSuccess),
                          backgroundColor: AppColors.success,
                        ),
                      );
                      context.read<ComplaintsCubit>().clearFeedback();
                    } else if (state.submitError != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(state.submitError!),
                          backgroundColor: AppColors.error,
                        ),
                      );
                      context.read<ComplaintsCubit>().clearFeedback();
                    }
                  },
                  builder: (context, state) {
                    return RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () =>
                          context.read<ComplaintsCubit>().loadComplaints(),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildFormCard(state),
                            const SizedBox(height: 20),
                            const Text(
                              AppStrings.previousComplaintsTitle,
                              style: AppTextStyle.sectionTitle,
                            ),
                            const SizedBox(height: 10),
                            _buildComplaintsSection(state),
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

  Widget _buildFormCard(ComplaintsState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              AppStrings.complaintsSubtitle,
              style: AppTextStyle.small,
            ),
            const SizedBox(height: 14),
            const Text(
              AppStrings.complaintTypeLabel,
              style: AppTextStyle.label,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.sky,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: _complaintTypes.map((option) {
                  final isSelected = option.apiValue == _selectedType;
                  return Expanded(
                    child: Material(
                      color: isSelected ? AppColors.ink : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: state.isSubmitting
                            ? null
                            : () => setState(
                                () => _selectedType = option.apiValue),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Center(
                            child: Text(
                              option.label,
                              style: AppTextStyle.bodySemiBold.copyWith(
                                color: isSelected
                                    ? AppColors.textOnDark
                                    : AppColors.ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),
            CustomTextField(
              label: AppStrings.complaintMessageLabel,
              hintText: AppStrings.complaintMessageHint,
              controller: _messageController,
              maxLines: 4,
              maxLength: 2000,
              readOnly: state.isSubmitting,
              validator: (value) {
                final trimmed = value?.trim() ?? '';
                if (trimmed.isEmpty) {
                  return AppStrings.enterRequiredField;
                }
                if (trimmed.length < 2) {
                  return AppStrings.complaintMessageMinError;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            CustomButton(
              text: AppStrings.sendComplaint,
              isLoading: state.isSubmitting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComplaintsSection(ComplaintsState state) {
    if (state.isLoadingList && state.complaints.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (state.listError != null && state.complaints.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              state.listError!,
              textAlign: TextAlign.center,
              style: AppTextStyle.body,
            ),
            const SizedBox(height: 14),
            CustomButton(
              text: AppStrings.retryConnection,
              width: 170,
              height: 44,
              onPressed: () =>
                  context.read<ComplaintsCubit>().loadComplaints(),
            ),
          ],
        ),
      );
    }

    if (state.complaints.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: const [
            Icon(
              Icons.forum_outlined,
              size: 40,
              color: AppColors.textHint,
            ),
            SizedBox(height: 10),
            Text(
              AppStrings.noComplaintsYet,
              textAlign: TextAlign.center,
              style: AppTextStyle.small,
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (int i = 0; i < state.complaints.length; i++) ...[
          ComplaintCard(complaint: state.complaints[i]),
          if (i < state.complaints.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

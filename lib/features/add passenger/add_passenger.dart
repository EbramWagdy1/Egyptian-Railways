import 'package:egyptianrailways/features/add%20passenger/widget/CustomFormFeild.dart';
import 'package:flutter/material.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';

class AddPassenger extends StatefulWidget {
  const AddPassenger({super.key});

  @override
  State<AddPassenger> createState() => _AddPassengerState();
}

class _AddPassengerState extends State<AddPassenger> {
  final _nameController = TextEditingController();
  final _nationalIdController = TextEditingController();
  final _ticketTypeController = TextEditingController();
  final _relationController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _nationalIdController.dispose();
    _ticketTypeController.dispose();
    _relationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(
                top: 12,
                bottom: 12,
                left: 16,
                right: 16,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    AppStrings.addPassenger,
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'ReemKufi',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    height: 34,
                    width: 34,
                    decoration: BoxDecoration(
                      color: AppColors.sky,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () {},
                      icon: Icon(
                        Icons.arrow_forward_sharp,
                        size: 18,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 24, left: 20, right: 20),
                child: Column(
                  children: [
                    Container(
                      height: 58,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.sky,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: () {},
                            child: Text(
                              AppStrings.scanId,
                              style: TextStyle(
                                color: AppColors.ink,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ),
                          Icon(
                            Icons.camera_alt_outlined,
                            color: AppColors.ink,
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      AppStrings.dataEnter,
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'Cairo',
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    PassengerFormFields(
                      nameController: _nameController,
                      nationalIdController: _nationalIdController,
                      ticketTypeController: _ticketTypeController,
                      relationController: _relationController,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(
                bottom: 14,
                top: 14,
              ),
              child: SizedBox(
                width: 353,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    AppStrings.savepasnger,
                    style: TextStyle(
                      color: AppColors.card,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

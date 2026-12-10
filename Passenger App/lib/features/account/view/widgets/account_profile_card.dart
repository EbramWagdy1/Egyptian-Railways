import 'package:egyptianrailways/core/utils/app_assets.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/features/account/model/account_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AccountProfileCard extends StatelessWidget {
  const AccountProfileCard({
    super.key,
    required this.user,
    this.onEditTap,
  });

  final AccountUserModel user;
  final VoidCallback? onEditTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.darkCardTrack,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: SvgPicture.asset(
                AppAssets.iconUser,
                width: 22,
                height: 22,
                colorFilter: const ColorFilter.mode(
                  AppColors.textOnDark,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.fullName,
                  style: AppTextStyle.h3.copyWith(
                    color: AppColors.textOnDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  user.email,
                  style: AppTextStyle.caption.copyWith(
                    color: AppColors.textOnDarkMuted,
                  ),
                ),
                if (user.phoneNumber.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      user.phoneNumber,
                      style: AppTextStyle.micro.copyWith(
                        color: AppColors.textOnDarkMuted,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onEditTap != null)
            IconButton(
              onPressed: onEditTap,
              icon: const Icon(
                Icons.edit_outlined,
                size: 18,
                color: AppColors.textOnDarkMuted,
              ),
            ),
        ],
      ),
    );
  }
}

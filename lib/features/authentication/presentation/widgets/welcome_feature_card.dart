import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/welcome_content.dart';

/// Dark-surface feature card for the Welcome onboarding section.
class WelcomeFeatureCard extends StatelessWidget {
  const WelcomeFeatureCard({super.key, required this.item});

  final WelcomeFeatureItem item;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.darkCardSurface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          border: Border.all(
            color: AppColors.darkCardBorder,
            width: AppSpacing.borderWidth,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: AppSpacing.iconCircle,
              height: AppSpacing.iconCircle,
              decoration: const BoxDecoration(
                color: AppColors.brandBrown,
                shape: BoxShape.circle,
              ),
              child: Icon(item.icon, color: AppColors.onDark, size: 22),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: AppTextStyles.title(color: AppColors.onDark),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    item.description,
                    style: AppTextStyles.body(color: AppColors.onDarkMuted),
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

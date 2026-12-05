import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/welcome_content.dart';

/// Compact 3-step numbered list explaining how Efoy works.
class WelcomeHowItWorks extends StatelessWidget {
  const WelcomeHowItWorks({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          WelcomeContent.howItWorksTitle,
          style: AppTextStyles.title(color: AppColors.onDark),
        ),
        const SizedBox(height: AppSpacing.md),
        ...WelcomeContent.howItWorksSteps.asMap().entries.map((entry) {
          final stepNumber = entry.key + 1;
          final stepText = entry.value;

          return Padding(
            padding: EdgeInsets.only(
              bottom: stepNumber < WelcomeContent.howItWorksSteps.length
                  ? AppSpacing.sm
                  : 0,
            ),
            child: MergeSemantics(
              child: Row(
                children: [
                  Container(
                    width: AppSpacing.stepCircle,
                    height: AppSpacing.stepCircle,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.brandBrown,
                        width: AppSpacing.borderWidth,
                      ),
                    ),
                    child: Text(
                      '$stepNumber',
                      style: AppTextStyles.label(color: AppColors.onDark),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      stepText,
                      style: AppTextStyles.body(color: AppColors.onDarkMuted),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

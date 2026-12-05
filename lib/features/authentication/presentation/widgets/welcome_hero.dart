import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/welcome_content.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import 'welcome_rings_painter.dart';

/// Full-viewport hero section for the Welcome screen.
class WelcomeHero extends StatelessWidget {
  const WelcomeHero({
    super.key,
    required this.minHeight,
    required this.onLearnMoreTap,
  });

  final double minHeight;
  final VoidCallback onLearnMoreTap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: Stack(
        children: [
          const Positioned.fill(
            child: ClipRect(
              child: IgnorePointer(
                child: CustomPaint(painter: WelcomeRingsPainter()),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.lg,
                AppSpacing.screenHorizontal,
                AppSpacing.md,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (minHeight - AppSpacing.xxl).clamp(
                    0.0,
                    double.infinity,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.xxl * 2),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          AppConstants.appName,
                          style: AppTextStyles.wordmark(),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          AppConstants.appNameAmharic,
                          style: AppTextStyles.wordmarkAmharic(),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      WelcomeContent.heroHeadline,
                      style: AppTextStyles.display(),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      WelcomeContent.heroSubtitle,
                      style: AppTextStyles.bodyLarge(
                        color: AppColors.onDarkMuted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    PrimaryButton(
                      label: WelcomeContent.getStartedLabel,
                      semanticsLabel: 'Get started, create an account',
                      onPressed: () => context.pushNamed(RouteNames.register),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SecondaryButton(
                      label: WelcomeContent.logInLabel,
                      semanticsLabel: 'Log in to existing account',
                      onPressed: () => context.pushNamed(RouteNames.login),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      AppConstants.emergencyDisclaimer,
                      style: AppTextStyles.caption(
                        color: AppColors.onDarkMuted.withValues(alpha: 0.75),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Center(
                      child: Semantics(
                        button: true,
                        label: 'Learn more about what Efoy does',
                        child: InkWell(
                          onTap: onLearnMoreTap,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusPill,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  WelcomeContent.learnMoreLabel,
                                  style: AppTextStyles.caption(
                                    color: AppColors.onDarkMuted,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xxs),
                                const Icon(
                                  Icons.keyboard_arrow_down,
                                  size: 18,
                                  color: AppColors.onDarkMuted,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

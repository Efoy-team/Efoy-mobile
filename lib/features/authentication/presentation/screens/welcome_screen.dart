import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../widgets/welcome_rings_painter.dart';

/// Entry Welcome screen matching the dark-surface Efoy design.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.dark,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: AppColors.darkSurface,
          body: Stack(
            children: [
              const Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: WelcomeRingsPainter()),
                ),
              ),
              SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenHorizontal,
                        vertical: AppSpacing.lg,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight - AppSpacing.xl,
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
                              'Find your therapist. Breathe easier.',
                              style: AppTextStyles.display(),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              'Verified therapists, a private space to work together, and Zemede, your AI wellness companion.',
                              style: AppTextStyles.bodyLarge(
                                color: AppColors.onDarkMuted,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            PrimaryButton(
                              label: 'Get started',
                              semanticsLabel: 'Get started, create an account',
                              onPressed: () =>
                                  context.pushNamed(RouteNames.register),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            SecondaryButton(
                              label: 'Log in',
                              semanticsLabel: 'Log in to existing account',
                              onPressed: () =>
                                  context.pushNamed(RouteNames.login),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              AppConstants.emergencyDisclaimer,
                              style: AppTextStyles.caption(
                                color: AppColors.onDarkMuted.withValues(
                                  alpha: 0.75,
                                ),
                              ),
                            ),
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
}

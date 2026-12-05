import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/welcome_content.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../widgets/welcome_feature_card.dart';
import '../widgets/welcome_hero.dart';
import '../widgets/welcome_how_it_works.dart';

/// Entry Welcome screen with full-viewport hero and scrollable onboarding details.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _detailsKey = GlobalKey();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToDetails() {
    final targetContext = _detailsKey.currentContext;
    if (targetContext == null) return;

    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    Scrollable.ensureVisible(
      targetContext,
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.dark,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: AppColors.darkSurface,
          body: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                controller: _scrollController,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WelcomeHero(
                      minHeight: constraints.maxHeight,
                      onLearnMoreTap: _scrollToDetails,
                    ),
                    SafeArea(
                      top: false,
                      child: Padding(
                        key: _detailsKey,
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screenHorizontal,
                          AppSpacing.xl,
                          AppSpacing.screenHorizontal,
                          AppSpacing.xl,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              WelcomeContent.sectionTitle,
                              style: AppTextStyles.headline(
                                color: AppColors.onDark,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              WelcomeContent.sectionIntro,
                              style: AppTextStyles.bodyLarge(
                                color: AppColors.onDarkMuted,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            ...WelcomeContent.features.map(
                              (item) => Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.sm,
                                ),
                                child: WelcomeFeatureCard(item: item),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            const WelcomeHowItWorks(),
                            const SizedBox(height: AppSpacing.xl),
                            PrimaryButton(
                              label: WelcomeContent.getStartedLabel,
                              semanticsLabel:
                                  'Get started, create an account from overview',
                              onPressed: () =>
                                  context.pushNamed(RouteNames.register),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            SecondaryButton(
                              label: WelcomeContent.logInLabel,
                              semanticsLabel:
                                  'Log in to existing account from overview',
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
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

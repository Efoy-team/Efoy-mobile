import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/placeholder_screen.dart';

/// Temporary Home placeholder screen with developer navigation links.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // TODO: remove when real navigation is built
  static const List<({String label, String routeName})> _devRoutes = [
    (label: 'Therapists for you', routeName: RouteNames.therapists),
    (label: 'Appointments', routeName: RouteNames.appointments),
    (label: 'Journal review', routeName: RouteNames.journal),
    (label: 'Chat', routeName: RouteNames.chat),
    (label: 'Zemede conversation', routeName: RouteNames.zemede),
    (label: 'Zemede settings', routeName: RouteNames.zemedeSettings),
    (label: 'Profile', routeName: RouteNames.profile),
    (label: 'Submit a concern', routeName: RouteNames.concern),
    (label: 'Welcome', routeName: RouteNames.welcome),
    (label: 'Login', routeName: RouteNames.login),
    (label: 'Register', routeName: RouteNames.register),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // TODO(task-3): connect to backend
    return PlaceholderScreen(
      title: 'Home',
      showBackButton: false,
      body: ListView(
        children: [
          Text('Home', style: theme.textTheme.headlineLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Coming soon',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: AppColors.subtleText,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          // TODO: remove when real navigation is built
          Text('Developer route index', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          ..._devRoutes.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: OutlinedButton(
                onPressed: () => context.pushNamed(item.routeName),
                child: Text(item.label),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

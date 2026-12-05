import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/placeholder_screen.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';
import '../../../authentication/presentation/providers/auth_state.dart';

/// Temporary Home placeholder screen with developer navigation links.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  // TODO: remove when real navigation is built
  static const List<({String label, String routeName})> _devRoutes = [
    (label: 'Profile', routeName: RouteNames.profile),
    (label: 'Therapists for you', routeName: RouteNames.therapists),
    (label: 'Appointments', routeName: RouteNames.appointments),
    (label: 'Journal review', routeName: RouteNames.journal),
    (label: 'Chat', routeName: RouteNames.chat),
    (label: 'Zemede conversation', routeName: RouteNames.zemede),
    (label: 'Zemede settings', routeName: RouteNames.zemedeSettings),
    (label: 'Submit a concern', routeName: RouteNames.concern),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final authState = ref.watch(authProvider);
    final user = authState is AuthAuthenticated ? authState.user : null;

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
          if (user != null) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.cream,
                borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.fullName ?? 'Patient',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    user.email,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.subtleText,
                    ),
                  ),
                ],
              ),
            ),
          ],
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
          // TODO: remove when real navigation is built
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: OutlinedButton(
              onPressed: () => ref.read(authProvider.notifier).logout(),
              child: const Text('Log out'),
            ),
          ),
        ],
      ),
    );
  }
}

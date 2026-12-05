import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/primary_button.dart';
import '../../features/appointments/presentation/screens/appointments_screen.dart';
import '../../features/authentication/presentation/screens/login_screen.dart';
import '../../features/authentication/presentation/screens/register_screen.dart';
import '../../features/authentication/presentation/screens/welcome_screen.dart';
import '../../features/chat/presentation/screens/chat_screen.dart';
import '../../features/concern/presentation/screens/submit_concern_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/journal/presentation/screens/journal_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/therapists/presentation/screens/therapists_screen.dart';
import '../../features/zemede/presentation/screens/zemede_conversation_screen.dart';
import '../../features/zemede/presentation/screens/zemede_settings_screen.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'route_names.dart';

/// Exposes the application's [GoRouter] instance via Riverpod.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: RoutePaths.welcome,
    // TODO(task-3): auth redirect guard
    routes: [
      GoRoute(
        path: RoutePaths.welcome,
        name: RouteNames.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: RoutePaths.login,
        name: RouteNames.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RoutePaths.register,
        name: RouteNames.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: RoutePaths.home,
        name: RouteNames.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: RoutePaths.therapists,
        name: RouteNames.therapists,
        builder: (context, state) => const TherapistsScreen(),
      ),
      GoRoute(
        path: RoutePaths.appointments,
        name: RouteNames.appointments,
        builder: (context, state) => const AppointmentsScreen(),
      ),
      GoRoute(
        path: RoutePaths.journal,
        name: RouteNames.journal,
        builder: (context, state) => const JournalScreen(),
      ),
      GoRoute(
        path: RoutePaths.chat,
        name: RouteNames.chat,
        builder: (context, state) => const ChatScreen(),
      ),
      GoRoute(
        path: RoutePaths.zemede,
        name: RouteNames.zemede,
        builder: (context, state) => const ZemedeConversationScreen(),
      ),
      GoRoute(
        path: RoutePaths.zemedeSettings,
        name: RouteNames.zemedeSettings,
        builder: (context, state) => const ZemedeSettingsScreen(),
      ),
      GoRoute(
        path: RoutePaths.profile,
        name: RouteNames.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: RoutePaths.concern,
        name: RouteNames.concern,
        builder: (context, state) => const SubmitConcernScreen(),
      ),
    ],
    errorBuilder: (context, state) =>
        _NotFoundScreen(uri: state.uri.toString()),
  );
});

class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen({required this.uri});

  final String uri;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
            vertical: AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Page not found', style: theme.textTheme.headlineLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'We could not find "$uri".',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: AppColors.subtleText,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: 'Go to welcome',
                onPressed: () => context.goNamed(RouteNames.welcome),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

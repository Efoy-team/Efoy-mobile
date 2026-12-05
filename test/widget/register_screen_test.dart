import 'package:efoy_mobile/app/router/route_names.dart';
import 'package:efoy_mobile/app/theme/app_theme.dart';
import 'package:efoy_mobile/features/authentication/presentation/screens/login_screen.dart';
import 'package:efoy_mobile/features/authentication/presentation/screens/register_screen.dart';
import 'package:efoy_mobile/features/home/presentation/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

Widget _buildTestRouterApp() {
  final router = GoRouter(
    initialLocation: RoutePaths.register,
    routes: [
      GoRoute(
        path: RoutePaths.register,
        name: RouteNames.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: RoutePaths.login,
        name: RouteNames.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RoutePaths.home,
        name: RouteNames.home,
        builder: (context, state) => const HomeScreen(),
      ),
    ],
  );
  return MaterialApp.router(theme: AppTheme.light, routerConfig: router);
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'Register shows errors for empty name, invalid email, weak password',
    (tester) async {
      await tester.pumpWidget(_buildTestRouterApp());
      await tester.pumpAndSettle();

      // Enter invalid email and weak password, leave name empty.
      await tester.enterText(
        find.widgetWithText(TextFormField, 'you@example.com'),
        'bad-email',
      );
      await tester.enterText(
        find.widgetWithText(
          TextFormField,
          'At least 8 characters, letter & number',
        ),
        'onlyletters',
      );

      await tester.tap(find.widgetWithText(ElevatedButton, 'Create account'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter your full name.'), findsOneWidget);
      expect(find.text('Please enter a valid email address.'), findsOneWidget);
      expect(
        find.text(
          'Password must be at least 8 characters and include a letter and a number.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('Register login link navigates to Login', (tester) async {
    await tester.pumpWidget(_buildTestRouterApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byType(TextButton));
    await tester.tap(find.byType(TextButton));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });
}

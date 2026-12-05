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
    initialLocation: RoutePaths.login,
    routes: [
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
    ],
  );
  return MaterialApp.router(theme: AppTheme.light, routerConfig: router);
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Login shows validation errors for empty and invalid input', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestRouterApp());
    await tester.pumpAndSettle();

    // Submit empty form.
    await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your email address.'), findsOneWidget);
    expect(find.text('Please enter your password.'), findsOneWidget);

    // Enter invalid email.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'you@example.com'),
      'invalid-email',
    );
    await tester.pumpAndSettle();
    expect(find.text('Please enter a valid email address.'), findsOneWidget);
  });

  testWidgets('Login accepts valid input and navigates to Home', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestRouterApp());
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'you@example.com'),
      'selam@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your password'),
      'secret',
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
    await tester.pump();
    expect(find.text('Please enter your email address.'), findsNothing);
    expect(find.text('Please enter a valid email address.'), findsNothing);
    expect(find.text('Please enter your password.'), findsNothing);

    await tester.pump(const Duration(milliseconds: 650));
    await tester.pumpAndSettle();
    expect(find.text('Developer route index'), findsOneWidget);
  });

  testWidgets('Login "Create an account" link navigates to Register', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestRouterApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byType(TextButton));
    await tester.pumpAndSettle();

    expect(find.text('Create your account'), findsOneWidget);
  });
}

import 'package:efoy_mobile/app/app.dart';
import 'package:efoy_mobile/core/constants/app_constants.dart';
import 'package:efoy_mobile/core/constants/welcome_content.dart';
import 'package:efoy_mobile/core/services/secure_storage/token_storage.dart';
import 'package:efoy_mobile/features/authentication/presentation/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import '../support/fake_auth_repository.dart';
import '../support/in_memory_token_storage.dart';

Widget _buildApp() {
  return ProviderScope(
    overrides: [
      tokenStorageProvider.overrideWithValue(InMemoryTokenStorage()),
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
    ],
    child: const EfoyApp(),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Welcome hero displays headline, buttons, and navigates', (
    tester,
  ) async {
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text(AppConstants.appNameAmharic), findsOneWidget);
    expect(find.text(WelcomeContent.heroHeadline), findsOneWidget);
    expect(find.text(WelcomeContent.getStartedLabel), findsNWidgets(2));
    expect(find.text(WelcomeContent.logInLabel), findsNWidgets(2));
    expect(find.text(AppConstants.emergencyDisclaimer), findsNWidgets(2));

    // Tap hero Get started -> navigates to Register screen.
    await tester.tap(find.text(WelcomeContent.getStartedLabel).first);
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);

    // Go back to Welcome.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text(WelcomeContent.heroHeadline), findsOneWidget);

    // Tap hero Log in -> navigates to Login screen.
    await tester.tap(find.text(WelcomeContent.logInLabel).first);
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets(
    'Welcome scrolls to onboarding section, cards, and bottom CTAs navigate',
    (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pumpAndSettle();

      final scrollable = find.byType(Scrollable).first;

      await tester.scrollUntilVisible(
        find.text(WelcomeContent.sectionTitle),
        200,
        scrollable: scrollable,
      );
      expect(find.text(WelcomeContent.sectionTitle), findsOneWidget);

      for (final feature in WelcomeContent.features) {
        await tester.scrollUntilVisible(
          find.text(feature.title),
          200,
          scrollable: scrollable,
        );
        expect(find.text(feature.title), findsOneWidget);
      }

      await tester.scrollUntilVisible(
        find.text(WelcomeContent.howItWorksTitle),
        200,
        scrollable: scrollable,
      );
      expect(find.text(WelcomeContent.howItWorksTitle), findsOneWidget);

      // Scroll to bottom Get started button and verify navigation.
      final bottomGetStarted = find.text(WelcomeContent.getStartedLabel).last;
      await tester.scrollUntilVisible(
        bottomGetStarted,
        200,
        scrollable: scrollable,
      );
      await tester.tap(bottomGetStarted);
      await tester.pumpAndSettle();
      expect(find.text('Create your account'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // Scroll to bottom Log in button and verify navigation.
      final bottomLogIn = find.text(WelcomeContent.logInLabel).last;
      await tester.scrollUntilVisible(bottomLogIn, 200, scrollable: scrollable);
      await tester.tap(bottomLogIn);
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
    },
  );

  testWidgets(
    'Welcome renders without overflow at 360x640 and 1.3x text scale',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: _buildApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text(WelcomeContent.logInLabel).last,
        200,
        scrollable: scrollable,
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    },
  );
}

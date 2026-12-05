import 'package:efoy_mobile/app/router/route_names.dart';
import 'package:efoy_mobile/app/theme/app_theme.dart';
import 'package:efoy_mobile/core/services/secure_storage/token_storage.dart';
import 'package:efoy_mobile/features/authentication/presentation/providers/auth_provider.dart';
import 'package:efoy_mobile/features/profile/data/models/patient_profile.dart';
import 'package:efoy_mobile/features/profile/presentation/providers/profile_provider.dart';
import 'package:efoy_mobile/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:efoy_mobile/features/profile/presentation/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_profile_repository.dart';
import '../support/in_memory_token_storage.dart';

Widget _buildEditProfileRouterApp(FakeProfileRepository profileRepo) {
  final router = GoRouter(
    initialLocation: RoutePaths.profile,
    routes: [
      GoRoute(
        path: RoutePaths.profile,
        name: RouteNames.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: RoutePaths.editProfile,
        name: RouteNames.editProfile,
        builder: (context, state) => const EditProfileScreen(),
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      tokenStorageProvider.overrideWithValue(InMemoryTokenStorage()),
      profileRepositoryProvider.overrideWithValue(profileRepo),
    ],
    child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'EditProfileScreen prefills values, disables Save until changed, validates, and sends only changed fields',
    (tester) async {
      final repo = FakeProfileRepository(
        initialProfile: const PatientProfile(
          id: 'p-1',
          fullName: 'Selamawit Bekele',
          displayName: 'Selam',
          language: 'en',
          timezone: 'Africa/Addis_Ababa',
          email: 'selam@example.com',
        ),
      );

      await tester.pumpWidget(_buildEditProfileRouterApp(repo));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Edit profile'));
      await tester.pumpAndSettle();

      // Prefilled values.
      expect(find.text('Selamawit Bekele'), findsOneWidget);
      expect(find.text('Selam'), findsOneWidget);
      expect(find.text('selam@example.com'), findsOneWidget);

      // Save is disabled initially.
      ElevatedButton saveButton() => tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Save changes'),
      );
      expect(saveButton().onPressed, isNull);

      // Clearing full name enables Save and triggers validation error on submit.
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Your full name'),
        '   ',
      );
      await tester.pumpAndSettle();
      expect(saveButton().onPressed, isNotNull);

      await tester.ensureVisible(
        find.widgetWithText(ElevatedButton, 'Save changes'),
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Save changes'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter your full name.'), findsOneWidget);
      expect(repo.lastUpdateRequest, isNull);

      // Restore full name and change only language to Amharic.
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Your full name'),
        'Selamawit Bekele',
      );
      await tester.tap(find.text('አማርኛ'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.widgetWithText(ElevatedButton, 'Save changes'),
      );
      await tester.ensureVisible(
        find.widgetWithText(ElevatedButton, 'Save changes'),
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Save changes'));
      await tester.pumpAndSettle();

      // Only language was sent, snackbar shown, returned to ProfileScreen.
      expect(repo.lastUpdateRequest, isNotNull);
      expect(repo.lastUpdateRequest!.toJson(), {'language': 'am'});
      expect(find.text('Profile updated'), findsOneWidget);
      expect(find.text('Edit profile'), findsOneWidget);
    },
  );
}

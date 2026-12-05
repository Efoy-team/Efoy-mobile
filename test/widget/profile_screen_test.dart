import 'dart:async';

import 'package:efoy_mobile/app/theme/app_theme.dart';
import 'package:efoy_mobile/core/errors/app_failure.dart';
import 'package:efoy_mobile/core/services/secure_storage/token_storage.dart';
import 'package:efoy_mobile/features/authentication/presentation/providers/auth_provider.dart';
import 'package:efoy_mobile/features/profile/data/models/patient_profile.dart';
import 'package:efoy_mobile/features/profile/presentation/providers/profile_provider.dart';
import 'package:efoy_mobile/features/profile/presentation/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_profile_repository.dart';
import '../support/in_memory_token_storage.dart';

Widget _buildProfileApp(FakeProfileRepository profileRepo) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      tokenStorageProvider.overrideWithValue(InMemoryTokenStorage()),
      profileRepositoryProvider.overrideWithValue(profileRepo),
    ],
    child: MaterialApp(theme: AppTheme.light, home: const ProfileScreen()),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('ProfileScreen shows loading, then loaded profile', (
    tester,
  ) async {
    final completer = Completer<PatientProfile>();
    final repo = FakeProfileRepository(completer: completer);

    await tester.pumpWidget(_buildProfileApp(repo));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(
      const PatientProfile(
        id: 'p-1',
        fullName: 'Selamawit Bekele',
        displayName: null,
        language: 'en',
        timezone: 'Africa/Addis_Ababa',
        email: 'selam@example.com',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Selamawit Bekele'), findsNWidgets(2));
    expect(find.text('Not set'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Africa/Addis_Ababa'), findsOneWidget);
    expect(find.text('Edit profile'), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);
  });

  testWidgets('ProfileScreen shows error state and retries', (tester) async {
    final repo = FakeProfileRepository(getFailure: const NetworkFailure());

    await tester.pumpWidget(_buildProfileApp(repo));
    await tester.pumpAndSettle();

    expect(find.text('Unable to load profile'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    repo.getFailure = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Selamawit Bekele'), findsNWidgets(2));
  });
}

import 'package:efoy_mobile/app/app.dart';
import 'package:efoy_mobile/core/errors/app_failure.dart';
import 'package:efoy_mobile/core/services/secure_storage/token_storage.dart';
import 'package:efoy_mobile/core/widgets/inline_error_banner.dart';
import 'package:efoy_mobile/core/widgets/inline_text_link.dart';
import 'package:efoy_mobile/features/authentication/presentation/providers/auth_provider.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import '../support/fake_auth_repository.dart';
import '../support/in_memory_token_storage.dart';

Widget _buildTestApp({FakeAuthRepository? authRepo}) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(
        authRepo ?? FakeAuthRepository(),
      ),
      tokenStorageProvider.overrideWithValue(InMemoryTokenStorage()),
    ],
    child: const EfoyApp(),
  );
}

Future<void> _navigateToRegister(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.tap(find.text('Get started').first);
  await tester.pumpAndSettle();
}

Offset _globalOffsetForTextIndex(
  WidgetTester tester,
  Finder richTextFinder,
  int charIndex,
) {
  final renderParagraph = tester.renderObject<RenderParagraph>(richTextFinder);
  final localOffset = renderParagraph.getOffsetForCaret(
    TextPosition(offset: charIndex),
    Rect.zero,
  );
  final lineHeight = renderParagraph.getFullHeightForCaret(
    TextPosition(offset: charIndex),
  );
  return renderParagraph.localToGlobal(
    Offset(localOffset.dx + 2, localOffset.dy + lineHeight / 2),
  );
}

List<TextSpan> _collectLeafSpans(InlineSpan span) {
  if (span is! TextSpan) return const [];
  final children = span.children;
  if (children == null || children.isEmpty) return [span];
  return [for (final child in children) ..._collectLeafSpans(child)];
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'Register shows errors for empty name, invalid email, weak password',
    (tester) async {
      await tester.pumpWidget(_buildTestApp());
      await _navigateToRegister(tester);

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

  testWidgets('Duplicate email on register shows conflict banner', (
    tester,
  ) async {
    final repo = FakeAuthRepository(registerFailure: const ConflictFailure());
    await tester.pumpWidget(_buildTestApp(authRepo: repo));
    await _navigateToRegister(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Selamawit Bekele'),
      'Selamawit Bekele',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'you@example.com'),
      'selam@example.com',
    );
    await tester.enterText(
      find.widgetWithText(
        TextFormField,
        'At least 8 characters, letter & number',
      ),
      'Efoy1234',
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Create account'));
    await tester.pumpAndSettle();

    expect(find.byType(InlineErrorBanner), findsOneWidget);
    expect(
      find.text('An account with this email already exists.'),
      findsOneWidget,
    );
  });

  testWidgets('Register only navigates when tapping "Log in", not plain text', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp());
    await _navigateToRegister(tester);

    final linkWidgetFinder = find.byType(InlineTextLink);
    expect(linkWidgetFinder, findsOneWidget);
    expect(
      find.descendant(of: linkWidgetFinder, matching: find.byType(TextButton)),
      findsNothing,
    );

    final richTextFinder = find.descendant(
      of: linkWidgetFinder,
      matching: find.byType(RichText),
    );
    final richText = tester.widget<RichText>(richTextFinder);
    final leafSpans = _collectLeafSpans(richText.text);
    expect(leafSpans.length, 2);
    expect(leafSpans[0].recognizer, isNull);
    expect(leafSpans[1].recognizer, isA<TapGestureRecognizer>());

    await tester.ensureVisible(linkWidgetFinder);
    await tester.pumpAndSettle();

    final plainTextOffset = _globalOffsetForTextIndex(
      tester,
      richTextFinder,
      3,
    );
    await tester.tapAt(plainTextOffset);
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('Welcome back'), findsNothing);

    const plainLen = 'Already have an account? '.length;
    final linkOffset = _globalOffsetForTextIndex(
      tester,
      richTextFinder,
      plainLen + 2,
    );
    await tester.tapAt(linkOffset);
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });
}

import 'package:efoy_mobile/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Welcome screen displays headline, buttons, and navigates', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: EfoyApp()));
    await tester.pumpAndSettle();

    expect(find.text('Efoy'), findsOneWidget);
    expect(find.text('እፎይ'), findsOneWidget);
    expect(find.text('Find your therapist. Breathe easier.'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
    expect(find.text('Efoy is not an emergency service.'), findsOneWidget);

    // Tap Get started -> navigates to Register screen.
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);

    // Go back to Welcome.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Find your therapist. Breathe easier.'), findsOneWidget);

    // Tap Log in -> navigates to Login screen.
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });
}

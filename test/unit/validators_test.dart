import 'package:efoy_mobile/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.validateEmail', () {
    test('returns null for valid emails including leading/trailing spaces', () {
      expect(Validators.validateEmail('selam@example.com'), isNull);
      expect(Validators.validateEmail('  selam.b+1@efoy.health  '), isNull);
    });

    test('returns error for null, empty, or whitespace-only', () {
      expect(Validators.validateEmail(null), isNotNull);
      expect(Validators.validateEmail(''), isNotNull);
      expect(Validators.validateEmail('   '), isNotNull);
    });

    test('returns error for invalid email formats', () {
      expect(Validators.validateEmail('notanemail'), isNotNull);
      expect(Validators.validateEmail('missing@domain'), isNotNull);
      expect(Validators.validateEmail('@nodomain.com'), isNotNull);
      expect(Validators.validateEmail('user@.com'), isNotNull);
      expect(Validators.validateEmail('user name@example.com'), isNotNull);
    });

    test('enforces max 320 character limit', () {
      const domain = '@example.com'; // 12 chars
      final validLocal = 'a' * (320 - domain.length);
      final tooLongLocal = 'a' * (321 - domain.length);

      expect(Validators.validateEmail('$validLocal$domain'), isNull);
      expect(Validators.validateEmail('$tooLongLocal$domain'), isNotNull);
    });
  });

  group('Validators.validateRegisterPassword', () {
    test('returns null for valid passwords at boundaries 8 and 128', () {
      expect(Validators.validateRegisterPassword('abcd1234'), isNull);
      expect(Validators.validateRegisterPassword('A1${'b' * 126}'), isNull);
    });

    test('returns error for null, empty, or whitespace-only', () {
      expect(Validators.validateRegisterPassword(null), isNotNull);
      expect(Validators.validateRegisterPassword(''), isNotNull);
      expect(Validators.validateRegisterPassword('        '), isNotNull);
    });

    test('returns error for 7 characters (below minimum 8)', () {
      expect(Validators.validateRegisterPassword('abc1234'), isNotNull);
    });

    test('returns error for 129 characters (above maximum 128)', () {
      expect(Validators.validateRegisterPassword('A1${'b' * 127}'), isNotNull);
    });

    test('returns error for letters only or numbers only', () {
      const expectedMsg =
          'Password must be at least 8 characters and include a letter and a number.';
      expect(Validators.validateRegisterPassword('abcdefgh'), expectedMsg);
      expect(Validators.validateRegisterPassword('12345678'), expectedMsg);
    });
  });

  group('Validators.validateLoginPassword', () {
    test('returns null for any non-empty password up to 128 chars', () {
      expect(Validators.validateLoginPassword('a'), isNull);
      expect(Validators.validateLoginPassword('123456'), isNull);
      expect(Validators.validateLoginPassword('x' * 128), isNull);
    });

    test('returns error for null, empty, or over 128 chars', () {
      expect(Validators.validateLoginPassword(null), isNotNull);
      expect(Validators.validateLoginPassword(''), isNotNull);
      expect(Validators.validateLoginPassword('x' * 129), isNotNull);
    });
  });

  group('Validators.validateFullName', () {
    test('returns null for valid names and trims whitespace', () {
      expect(Validators.validateFullName('Selamawit Bekele'), isNull);
      expect(Validators.validateFullName('  Selam  '), isNull);
      expect(Validators.validateFullName('A' * 120), isNull);
    });

    test(
      'returns error for null, empty, whitespace-only, or over 120 chars',
      () {
        expect(Validators.validateFullName(null), isNotNull);
        expect(Validators.validateFullName(''), isNotNull);
        expect(Validators.validateFullName('   '), isNotNull);
        expect(Validators.validateFullName('A' * 121), isNotNull);
      },
    );
  });

  group('Profile validators', () {
    test('validateProfileFullName enforces non-empty and max 120 chars', () {
      expect(Validators.validateProfileFullName('Selam'), isNull);
      expect(Validators.validateProfileFullName('A' * 120), isNull);
      expect(Validators.validateProfileFullName(''), isNotNull);
      expect(Validators.validateProfileFullName('   '), isNotNull);
      expect(Validators.validateProfileFullName('A' * 121), isNotNull);
    });

    test('validateDisplayName allows empty and enforces max 120 chars', () {
      expect(Validators.validateDisplayName(null), isNull);
      expect(Validators.validateDisplayName(''), isNull);
      expect(Validators.validateDisplayName('   '), isNull);
      expect(Validators.validateDisplayName('Selam'), isNull);
      expect(Validators.validateDisplayName('A' * 120), isNull);
      expect(Validators.validateDisplayName('A' * 121), isNotNull);
    });

    test('validateLanguage accepts en and am only', () {
      expect(Validators.validateLanguage('en'), isNull);
      expect(Validators.validateLanguage('am'), isNull);
      expect(Validators.validateLanguage('fr'), isNotNull);
      expect(Validators.validateLanguage(null), isNotNull);
    });

    test('validateTimezone accepts supported zones and rejects invalid', () {
      expect(Validators.validateTimezone('Africa/Addis_Ababa'), isNull);
      expect(Validators.validateTimezone('UTC'), isNull);
      expect(Validators.validateTimezone(''), isNotNull);
      expect(Validators.validateTimezone('Mars/Olympus'), isNotNull);
    });
  });
}

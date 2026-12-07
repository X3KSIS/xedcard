import 'package:flutter_test/flutter_test.dart';
import 'package:xedcard/features/profile/domain/profile.dart';
import 'package:xedcard/features/profile/domain/profile_validation.dart';

void main() {
  group('ProfileValidation.fullName', () {
    test('is required', () {
      expect(ProfileValidation.fullName('   '), ProfileFieldError.required);
    });

    test('accepts a normal name', () {
      expect(ProfileValidation.fullName('Chanda Mwila'), isNull);
    });

    test('rejects names over 100 characters', () {
      expect(ProfileValidation.fullName('a' * 101), ProfileFieldError.tooLong);
      expect(ProfileValidation.fullName('a' * 100), isNull);
    });
  });

  group('ProfileValidation.phone', () {
    test('is optional', () {
      expect(ProfileValidation.phone(''), isNull);
    });

    test('accepts international format with readability characters', () {
      expect(ProfileValidation.phone('+260 97-123 4567'), isNull);
      expect(ProfileValidation.phone('+260971234567'), isNull);
    });

    test('rejects local format and leading zero country codes', () {
      expect(
        ProfileValidation.phone('0971234567'),
        ProfileFieldError.invalidPhone,
      );
      expect(
        ProfileValidation.phone('+0971234567'),
        ProfileFieldError.invalidPhone,
      );
    });

    test('normalisePhone strips spaces, dashes and brackets', () {
      expect(
        ProfileValidation.normalisePhone('+260 (97) 123-4567'),
        '+260971234567',
      );
    });
  });

  group('ProfileValidation.email', () {
    test('is optional', () {
      expect(ProfileValidation.email(''), isNull);
    });

    test('accepts a valid address', () {
      expect(ProfileValidation.email('chanda@example.com'), isNull);
    });

    test('rejects an invalid address', () {
      expect(
        ProfileValidation.email('chanda@example'),
        ProfileFieldError.invalidEmail,
      );
    });
  });

  test('optionalText counts code points like Postgres char_length', () {
    // Each "é" is one code point, so 100 of them fit in a 100-character limit.
    expect(ProfileValidation.optionalText('é' * 100, 100), isNull);
    expect(
      ProfileValidation.optionalText('é' * 101, 100),
      ProfileFieldError.tooLong,
    );
  });

  group('Profile.initials', () {
    test('uses the first letter of up to two words', () {
      expect(const Profile(fullName: 'chanda mwila banda').initials, 'CM');
    });

    test('is empty when there is no name', () {
      expect(const Profile().initials, isEmpty);
    });
  });
}

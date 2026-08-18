import 'package:flutter_test/flutter_test.dart';
import 'package:posts_app/core/error/exceptions.dart';
import 'package:posts_app/features/auth/data/models/auth_session_model.dart';
import 'package:posts_app/features/auth/data/models/user_model.dart';

import '../../../helpers/fixtures.dart';

void main() {
  group('UserModel', () {
    test('fromJson_withValidPayload_mapsEveryField', () {
      final model = UserModel.fromJson(Fixtures.loginResponse());

      expect(model.id, 1);
      expect(model.username, 'emilys');
      expect(model.email, 'emily.johnson@x.dummyjson.com');
      expect(model.firstName, 'Emily');
      expect(model.lastName, 'Johnson');
      expect(model.image, isNotNull);
    });

    test('fromJson_withMissingId_throwsParsingException', () {
      final json = Fixtures.loginResponse()..remove('id');
      expect(() => UserModel.fromJson(json), throwsA(isA<ParsingException>()));
    });

    test('fromJson_withNonIntegerId_throwsParsingException', () {
      final json = Fixtures.loginResponse()..['id'] = 'not-a-number';
      expect(() => UserModel.fromJson(json), throwsA(isA<ParsingException>()));
    });

    test('fromJson_withMissingOptionalStrings_defaultsToEmpty', () {
      final json = Fixtures.loginResponse()
        ..remove('firstName')
        ..remove('image');

      final model = UserModel.fromJson(json);

      expect(model.firstName, isEmpty);
      expect(model.image, isNull);
    });

    test('toJson_thenFromJson_roundTripsWithoutLoss', () {
      final original = UserModel.fromJson(Fixtures.loginResponse());
      final restored = UserModel.fromJson(original.toJson());

      expect(restored, equals(original));
    });

    test('fullName_withBothNames_joinsThem', () {
      final model = UserModel.fromJson(Fixtures.loginResponse());
      expect(model.fullName, 'Emily Johnson');
    });

    test('fullName_withNoNames_fallsBackToUsername', () {
      final json = Fixtures.loginResponse()
        ..['firstName'] = ''
        ..['lastName'] = '';

      expect(UserModel.fromJson(json).fullName, 'emilys');
    });

    test('initials_withBothNames_returnsTwoUppercaseLetters', () {
      expect(UserModel.fromJson(Fixtures.loginResponse()).initials, 'EJ');
    });

    test('initials_withOnlyUsername_returnsFirstLetter', () {
      final json = Fixtures.loginResponse()
        ..['firstName'] = ''
        ..['lastName'] = '';

      expect(UserModel.fromJson(json).initials, 'E');
    });
  });

  group('AuthSessionModel', () {
    test('fromLoginResponse_withValidPayload_extractsUserAndTokens', () {
      final session = AuthSessionModel.fromLoginResponse(Fixtures.loginResponse());

      expect(session.accessToken, 'access-token-123');
      expect(session.refreshToken, 'refresh-token-456');
      expect(session.user.username, 'emilys');
    });

    test('fromLoginResponse_withLegacyTokenKey_stillResolvesAccessToken', () {
      final json = Fixtures.loginResponse()
        ..remove('accessToken')
        ..['token'] = 'legacy-token';

      expect(
        AuthSessionModel.fromLoginResponse(json).accessToken,
        'legacy-token',
      );
    });

    test('fromLoginResponse_withoutAnyToken_throwsParsingException', () {
      final json = Fixtures.loginResponse()..remove('accessToken');

      expect(
        () => AuthSessionModel.fromLoginResponse(json),
        throwsA(isA<ParsingException>()),
      );
    });

    test('fromLoginResponse_withEmptyToken_throwsParsingException', () {
      final json = Fixtures.loginResponse(accessToken: '');

      expect(
        () => AuthSessionModel.fromLoginResponse(json),
        throwsA(isA<ParsingException>()),
      );
    });

    test('toCacheJson_thenFromCacheJson_roundTripsWithoutLoss', () {
      final original = AuthSessionModel.fromLoginResponse(Fixtures.loginResponse());
      final restored = AuthSessionModel.fromCacheJson(original.toCacheJson());

      expect(restored.accessToken, original.accessToken);
      expect(restored.refreshToken, original.refreshToken);
      expect(restored.user, equals(original.user));
    });

    test('fromCacheJson_withMalformedPayload_throwsParsingException', () {
      expect(
        () => AuthSessionModel.fromCacheJson(const <String, dynamic>{'accessToken': 'abc'}),
        throwsA(isA<ParsingException>()),
      );
    });
  });
}

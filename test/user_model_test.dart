import 'package:flutter_test/flutter_test.dart';
import 'package:news_bay/library.dart';

void main() {
  group('fromJson', () {
    test('fromJson_withCompleteJson_mapsAllFields', () {
      final json = {
        'id': 1,
        'username': 'emilys',
        'email': 'emily.johnson@x.dummyjson.com',
        'firstName': 'Emily',
        'lastName': 'Johnson',
        'gender': 'female',
        'image': 'https://dummyjson.com/icon/emilys/128',
        'accessToken': 'token-abc',
        'refreshToken': 'refresh-abc',
      };

      final user = UserModel.fromJson(json);

      expect(user.id, 1);
      expect(user.username, 'emilys');
      expect(user.email, 'emily.johnson@x.dummyjson.com');
      expect(user.accessToken, 'token-abc');
      expect(user.refreshToken, 'refresh-abc');
    });

    test('fromJson_withLegacyTokenField_fallsBackToTokenKey', () {
      final json = {
        'id': 1,
        'username': 'emilys',
        'email': 'e@x.com',
        'firstName': 'Emily',
        'lastName': 'Johnson',
        'gender': 'female',
        'image': '',
        'token': 'legacy-token',
        'refreshToken': 'refresh-abc',
      };

      final user = UserModel.fromJson(json);

      expect(user.accessToken, 'legacy-token');
    });

    test('fromJson_withMissingOptionalStringFields_defaultsToEmptyString', () {
      final json = {'id': 1};

      final user = UserModel.fromJson(json);

      expect(user.id, 1);
      expect(user.username, '');
      expect(user.email, '');
      expect(user.accessToken, '');
      expect(user.refreshToken, '');
    });

    test('fromJson_withMissingId_throws', () {
      final json = {'username': 'emilys'};

      expect(() => UserModel.fromJson(json), throwsA(isA<TypeError>()));
    });
  });

  group('toJson', () {
    test('toJson_thenFromJson_roundTripsToEquivalentModel', () {
      final original = UserModel(
        id: 1,
        username: 'emilys',
        email: 'e@x.com',
        firstName: 'Emily',
        lastName: 'Johnson',
        gender: 'female',
        image: 'img.png',
        accessToken: 'token-abc',
        refreshToken: 'refresh-abc',
      );

      final roundTripped = UserModel.fromJson(original.toJson());

      expect(roundTripped.id, original.id);
      expect(roundTripped.username, original.username);
      expect(roundTripped.accessToken, original.accessToken);
      expect(roundTripped.refreshToken, original.refreshToken);
    });
  });
}

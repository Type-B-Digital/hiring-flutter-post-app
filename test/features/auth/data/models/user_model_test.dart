import 'package:flutter_test/flutter_test.dart';
import 'package:newsbay/features/auth/data/models/user_model.dart';
import 'package:newsbay/features/auth/domain/entities/user.dart';

void main() {
  const tUserModel = UserModel(
    id: 1,
    username: 'emilys',
    email: 'emilys@dummyjson.com',
    firstName: 'Emily',
    lastName: 'Smith',
    gender: 'female',
    image: 'https://dummyjson.com/icon/emilys/128',
    accessToken: 'mock_access_token',
    refreshToken: 'mock_refresh_token',
  );

  final tUserJson = {
    'id': 1,
    'username': 'emilys',
    'email': 'emilys@dummyjson.com',
    'firstName': 'Emily',
    'lastName': 'Smith',
    'gender': 'female',
    'image': 'https://dummyjson.com/icon/emilys/128',
    'accessToken': 'mock_access_token',
    'refreshToken': 'mock_refresh_token',
  };

  group('UserModel', () {
    test('subclass_isSubclassOfUserEntity_returnsTrue', () {
      expect(tUserModel, isA<User>());
    });

    test('fromJson_withCompleteValidJson_returnsCorrectUserModel', () {
      final result = UserModel.fromJson(tUserJson);

      expect(result, equals(tUserModel));
      expect(result.id, 1);
      expect(result.username, 'emilys');
      expect(result.email, 'emilys@dummyjson.com');
      expect(result.firstName, 'Emily');
      expect(result.lastName, 'Smith');
      expect(result.fullName, 'Emily Smith');
      expect(result.gender, 'female');
      expect(result.image, 'https://dummyjson.com/icon/emilys/128');
      expect(result.accessToken, 'mock_access_token');
      expect(result.refreshToken, 'mock_refresh_token');
    });

    test('fromJson_withEmptyOrNullFields_returnsUserModelWithDefaultValues', () {
      final emptyJson = <String, dynamic>{};

      final result = UserModel.fromJson(emptyJson);

      expect(result.id, 0);
      expect(result.username, '');
      expect(result.email, '');
      expect(result.firstName, '');
      expect(result.lastName, '');
      expect(result.fullName, '');
      expect(result.gender, '');
      expect(result.image, '');
      expect(result.accessToken, '');
      expect(result.refreshToken, '');
    });

    test('toJson_withUserModel_returnsExpectedJsonMap', () {
      final result = tUserModel.toJson();

      expect(result, equals(tUserJson));
    });

    test('fromEntity_withUserEntity_returnsMatchingUserModel', () {
      const userEntity = User(
        id: 2,
        username: 'michaelw',
        email: 'michaelw@dummyjson.com',
        firstName: 'Michael',
        lastName: 'Williams',
        gender: 'male',
        image: 'https://dummyjson.com/icon/michaelw/128',
        accessToken: 'token_123',
        refreshToken: 'refresh_123',
      );

      final result = UserModel.fromEntity(userEntity);

      expect(result.id, 2);
      expect(result.username, 'michaelw');
      expect(result.email, 'michaelw@dummyjson.com');
      expect(result.firstName, 'Michael');
      expect(result.lastName, 'Williams');
      expect(result.fullName, 'Michael Williams');
      expect(result.accessToken, 'token_123');
    });

    test('fullName_whenOnlyFirstNameProvided_returnsTrimmedName', () {
      const user = UserModel(
        id: 3,
        username: 'solo',
        email: 'solo@dummyjson.com',
        firstName: 'Solo',
        lastName: '',
        gender: 'male',
        image: '',
        accessToken: '',
        refreshToken: '',
      );

      expect(user.fullName, 'Solo');
    });
  });
}

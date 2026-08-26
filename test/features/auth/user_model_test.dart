import 'package:flutter_post_app/core/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const tUserJson = {
    'id': 1,
    'username': 'emilys',
    'email': 'emily.johnson@x.dummyjson.com',
    'firstName': 'Emily',
    'lastName': 'Johnson',
    'image': 'https://dummyjson.com/icon/emilys/128',
    'accessToken': 'test_token_123',
  };

  const tUser = User(
    id: 1,
    username: 'emilys',
    email: 'emily.johnson@x.dummyjson.com',
    firstName: 'Emily',
    lastName: 'Johnson',
    image: 'https://dummyjson.com/icon/emilys/128',
    token: 'test_token_123',
  );

  group('User Model Serialization', () {
    test('fromJson_validMap_returnsUserEntity', () {
      final result = User.fromJson(tUserJson);
      expect(result, equals(tUser));
    });

    test('toJson_userInstance_returnsValidMap', () {
      final result = tUser.toJson();
      expect(result['id'], 1);
      expect(result['username'], 'emilys');
      expect(result['accessToken'], 'test_token_123');
    });

    test('initials_firstNameAndLastName_returnsCapitalInitials', () {
      expect(tUser.initials, 'EJ');
      expect(tUser.fullName, 'Emily Johnson');
    });
  });
}

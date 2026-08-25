import 'package:flutter_test/flutter_test.dart';
import 'package:news_bay/src/core/data/models/user_model.dart';
import 'package:news_bay/src/core/error/exceptions.dart';

void main() {
  group('UserModel', () {
    test('fromJson_withValidJson_returnsUserModel', () {
      final json = {
        'id': 1,
        'username': 'emilys',
        'email': 'emily.johnson@x.dummyjson.com',
        'firstName': 'Emily',
        'lastName': 'Johnson',
        'image': 'https://dummyjson.com/icon/emilys/128',
      };

      final model = UserModel.fromJson(json);

      expect(model.id, 1);
      expect(model.username, 'emilys');
      expect(model.email, 'emily.johnson@x.dummyjson.com');
      expect(model.firstName, 'Emily');
      expect(model.lastName, 'Johnson');
      expect(model.image, 'https://dummyjson.com/icon/emilys/128');
    });

    test('fromJson_withMissingOptionalFields_fillsDefaults', () {
      final json = {'id': 2, 'username': 'michaelw'};

      final model = UserModel.fromJson(json);

      expect(model.email, null);
      expect(model.firstName, null);
      expect(model.lastName, null);
      expect(model.image, null);
    });

    test('fromJson_withMalformedJson_throwsParsingException', () {
      final json = {'username': 'emilys'};

      expect(() => UserModel.fromJson(json), throwsA(isA<ParsingException>()));
    });

    test('toJson_returnsExpectedMap', () {
      const model = UserModel(
        id: 1,
        username: 'emilys',
        email: 'emily.johnson@x.dummyjson.com',
        firstName: 'Emily',
        lastName: 'Johnson',
      );

      final json = model.toJson();

      expect(json['id'], 1);
      expect(json['username'], 'emilys');
    });
  });
}

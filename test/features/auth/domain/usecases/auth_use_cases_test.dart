import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:newsbay/core/error/failures.dart';
import 'package:newsbay/core/error/result.dart';
import 'package:newsbay/features/auth/domain/entities/user.dart';
import 'package:newsbay/features/auth/domain/repositories/auth_repository.dart';
import 'package:newsbay/features/auth/domain/usecases/get_cached_user_use_case.dart';
import 'package:newsbay/features/auth/domain/usecases/login_use_case.dart';
import 'package:newsbay/features/auth/domain/usecases/logout_use_case.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockRepository;
  late LoginUseCase loginUseCase;
  late GetCachedUserUseCase getCachedUserUseCase;
  late LogoutUseCase logoutUseCase;

  setUp(() {
    mockRepository = MockAuthRepository();
    loginUseCase = LoginUseCase(mockRepository);
    getCachedUserUseCase = GetCachedUserUseCase(mockRepository);
    logoutUseCase = LogoutUseCase(mockRepository);
  });

  const tUser = User(
    id: 1,
    username: 'emilys',
    email: 'emilys@dummyjson.com',
    firstName: 'Emily',
    lastName: 'Smith',
    gender: 'female',
    image: 'https://dummyjson.com/icon/emilys/128',
    accessToken: 'token',
    refreshToken: 'refresh',
  );

  group('LoginUseCase', () {
    test('call_whenRepositorySucceeds_returnsSuccessWithUser', () async {
      when(
        () => mockRepository.login(username: 'emilys', password: 'password'),
      ).thenAnswer((_) async => const Success(tUser));

      final result = await loginUseCase(username: 'emilys', password: 'password');

      expect(result, isA<Success<User>>());
      expect((result as Success<User>).data, tUser);
      verify(() => mockRepository.login(username: 'emilys', password: 'password')).called(1);
    });

    test('call_whenRepositoryFails_returnsErrWithFailure', () async {
      when(
        () => mockRepository.login(username: 'emilys', password: 'password'),
      ).thenAnswer((_) async => const Err(InvalidCredentialsFailure()));

      final result = await loginUseCase(username: 'emilys', password: 'password');

      expect(result, isA<Err<User>>());
      expect((result as Err<User>).failure, isA<InvalidCredentialsFailure>());
    });
  });

  group('GetCachedUserUseCase', () {
    test('call_whenCachedUserExists_returnsSuccessWithUser', () async {
      when(
        () => mockRepository.getCachedUser(),
      ).thenAnswer((_) async => const Success<User?>(tUser));

      final result = await getCachedUserUseCase();

      expect(result, isA<Success<User?>>());
      expect((result as Success<User?>).data, tUser);
      verify(() => mockRepository.getCachedUser()).called(1);
    });

    test('call_whenNoCachedUser_returnsSuccessWithNull', () async {
      when(
        () => mockRepository.getCachedUser(),
      ).thenAnswer((_) async => const Success<User?>(null));

      final result = await getCachedUserUseCase();

      expect(result, isA<Success<User?>>());
      expect((result as Success<User?>).data, isNull);
    });
  });

  group('LogoutUseCase', () {
    test('call_whenLogoutSucceeds_returnsSuccess', () async {
      when(
        () => mockRepository.logout(),
      ).thenAnswer((_) async => const Success<void>(null));

      final result = await logoutUseCase();

      expect(result, isA<Success<void>>());
      verify(() => mockRepository.logout()).called(1);
    });

    test('call_whenLogoutFails_returnsErr', () async {
      when(
        () => mockRepository.logout(),
      ).thenAnswer((_) async => const Err<void>(CacheFailure()));

      final result = await logoutUseCase();

      expect(result, isA<Err<void>>());
    });
  });
}

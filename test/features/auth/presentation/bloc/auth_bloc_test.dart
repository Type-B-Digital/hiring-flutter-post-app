import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:newsbay/core/error/failures.dart';
import 'package:newsbay/core/error/result.dart';
import 'package:newsbay/features/auth/domain/entities/user.dart';
import 'package:newsbay/features/auth/domain/usecases/get_cached_user_use_case.dart';
import 'package:newsbay/features/auth/domain/usecases/login_use_case.dart';
import 'package:newsbay/features/auth/domain/usecases/logout_use_case.dart';
import 'package:newsbay/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:newsbay/features/auth/presentation/bloc/auth_event.dart';
import 'package:newsbay/features/auth/presentation/bloc/auth_state.dart';

class MockLoginUseCase extends Mock implements LoginUseCase {}

class MockGetCachedUserUseCase extends Mock implements GetCachedUserUseCase {}

class MockLogoutUseCase extends Mock implements LogoutUseCase {}

void main() {
  late MockLoginUseCase mockLoginUseCase;
  late MockGetCachedUserUseCase mockGetCachedUserUseCase;
  late MockLogoutUseCase mockLogoutUseCase;

  setUp(() {
    mockLoginUseCase = MockLoginUseCase();
    mockGetCachedUserUseCase = MockGetCachedUserUseCase();
    mockLogoutUseCase = MockLogoutUseCase();
  });

  const tUser = User(
    id: 1,
    username: 'emilys',
    email: 'emilys@dummyjson.com',
    firstName: 'Emily',
    lastName: 'Smith',
    gender: 'female',
    image: 'https://dummyjson.com/icon/emilys/128',
    accessToken: 'token_123',
    refreshToken: 'refresh_123',
  );

  AuthBloc buildBloc() {
    return AuthBloc(
      loginUseCase: mockLoginUseCase,
      getCachedUserUseCase: mockGetCachedUserUseCase,
      logoutUseCase: mockLogoutUseCase,
    );
  }

  group('AuthBloc', () {
    test('initialState_isAuthInitial', () {
      expect(buildBloc().state, const AuthInitial());
    });

    group('AuthCheckRequested', () {
      blocTest<AuthBloc, AuthState>(
        'emits_loadingThenAuthenticated_whenCachedUserExists',
        build: () {
          when(() => mockGetCachedUserUseCase())
              .thenAnswer((_) async => const Success(tUser));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const AuthCheckRequested()),
        expect: () => const [
          AuthLoading(),
          AuthAuthenticated(user: tUser),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'emits_loadingThenUnauthenticated_whenNoCachedUser',
        build: () {
          when(() => mockGetCachedUserUseCase())
              .thenAnswer((_) async => const Success(null));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const AuthCheckRequested()),
        expect: () => const [
          AuthLoading(),
          AuthUnauthenticated(),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'emits_loadingThenUnauthenticated_whenGetCachedUserFails',
        build: () {
          when(() => mockGetCachedUserUseCase())
              .thenAnswer((_) async => const Err(CacheFailure()));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const AuthCheckRequested()),
        expect: () => const [
          AuthLoading(),
          AuthUnauthenticated(),
        ],
      );
    });

    group('AuthLoginRequested', () {
      blocTest<AuthBloc, AuthState>(
        'emits_loadingThenAuthenticated_whenLoginSucceeds',
        build: () {
          when(
            () => mockLoginUseCase(
              username: 'emilys',
              password: 'emilyspass',
            ),
          ).thenAnswer((_) async => const Success(tUser));
          return buildBloc();
        },
        act: (bloc) => bloc.add(
          const AuthLoginRequested(
            username: 'emilys',
            password: 'emilyspass',
          ),
        ),
        expect: () => const [
          AuthLoading(),
          AuthAuthenticated(user: tUser),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'emits_loadingThenFailure_whenLoginFailsWithInvalidCredentials',
        build: () {
          when(
            () => mockLoginUseCase(
              username: 'wrong',
              password: 'wrong',
            ),
          ).thenAnswer(
            (_) async => const Err(
              InvalidCredentialsFailure(message: 'Invalid username or password.'),
            ),
          );
          return buildBloc();
        },
        act: (bloc) => bloc.add(
          const AuthLoginRequested(
            username: 'wrong',
            password: 'wrong',
          ),
        ),
        expect: () => const [
          AuthLoading(),
          AuthFailure(message: 'Invalid username or password.'),
        ],
      );
    });

    group('AuthLogoutRequested', () {
      blocTest<AuthBloc, AuthState>(
        'emits_loadingThenUnauthenticated_whenLogoutSucceeds',
        build: () {
          when(() => mockLogoutUseCase())
              .thenAnswer((_) async => const Success(null));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const AuthLogoutRequested()),
        expect: () => const [
          AuthLoading(),
          AuthUnauthenticated(),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'emits_loadingThenFailure_whenLogoutFails',
        build: () {
          when(() => mockLogoutUseCase())
              .thenAnswer((_) async => const Err(CacheFailure(message: 'Failed to clear cache.')));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const AuthLogoutRequested()),
        expect: () => const [
          AuthLoading(),
          AuthFailure(message: 'Failed to clear cache.'),
        ],
      );
    });
  });
}

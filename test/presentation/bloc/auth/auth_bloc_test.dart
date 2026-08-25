import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';
import 'package:news_bay/src/core/domain/entities/user_entity.dart';
import 'package:news_bay/src/core/error/failures.dart';
import 'package:news_bay/src/feature/authentication/presentation/bloc/auth/auth_bloc.dart';
import 'package:news_bay/src/feature/authentication/presentation/bloc/auth/auth_event.dart';
import 'package:news_bay/src/feature/authentication/presentation/bloc/auth/auth_state.dart';
import '../../../helpers/test_helpers.dart';

void main() {
  late MockAuthRepository authRepository;

  const tUser = User(
    id: 1,
    username: 'emilys',
    email: 'emily.johnson@x.dummyjson.com',
    firstName: 'Emily',
    lastName: 'Johnson',
  );

  setUp(() {
    authRepository = MockAuthRepository();
  });

  AuthBloc buildBloc() => AuthBloc(authRepository: authRepository);

  group('AuthCheckRequested', () {
    blocTest<AuthBloc, AuthState>(
      'checkRequested_withRestoredSession_emitsAuthenticated',
      build: () {
        when(
          () => authRepository.restoreSession(),
        ).thenAnswer((_) async => const Right(tUser));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const AuthCheckRequested()),
      expect: () => [
        const AuthState(status: AuthStatus.checking),
        const AuthState(status: AuthStatus.authenticated, user: tUser),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'checkRequested_withNoSession_emitsUnauthenticated',
      build: () {
        when(
          () => authRepository.restoreSession(),
        ).thenAnswer((_) async => const Right(null));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const AuthCheckRequested()),
      expect: () => [
        const AuthState(status: AuthStatus.checking),
        const AuthState(status: AuthStatus.unauthenticated),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'checkRequested_onNetworkFailure_emitsUnauthenticatedWithError',
      build: () {
        when(
          () => authRepository.restoreSession(),
        ).thenAnswer((_) async => const Left(NetworkFailure('no internet')));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const AuthCheckRequested()),
      expect: () => [
        const AuthState(status: AuthStatus.checking),
        const AuthState(
          status: AuthStatus.unauthenticated,
          errorMessage: 'no internet',
        ),
      ],
    );
  });

  group('AuthLoginRequested', () {
    blocTest<AuthBloc, AuthState>(
      'login_withValidCredentials_returnsUserAndStoresToken (emits authenticated)',
      build: () {
        when(
          () =>
              authRepository.login(username: 'emilys', password: 'emilyspass'),
        ).thenAnswer((_) async => const Right(tUser));
        return buildBloc();
      },
      act: (bloc) => bloc.add(
        const AuthLoginRequested(username: 'emilys', password: 'emilyspass'),
      ),
      expect: () => [
        const AuthState(status: AuthStatus.loginInProgress),
        const AuthState(status: AuthStatus.authenticated, user: tUser),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'login_withInvalidCredentials_emitsLoginFailure',
      build: () {
        when(
          () => authRepository.login(username: 'emilys', password: 'wrong'),
        ).thenAnswer(
          (_) async =>
              const Left(UnauthorizedFailure('Invalid username or password.')),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(
        const AuthLoginRequested(username: 'emilys', password: 'wrong'),
      ),
      expect: () => [
        const AuthState(status: AuthStatus.loginInProgress),
        const AuthState(
          status: AuthStatus.loginFailure,
          errorMessage: 'Invalid username or password.',
        ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'login_withEmptyFields_emitsLoginFailureWithoutCallingRepository',
      build: buildBloc,
      act: (bloc) =>
          bloc.add(const AuthLoginRequested(username: '', password: '')),
      expect: () => [
        const AuthState(
          status: AuthStatus.loginFailure,
          errorMessage: 'Username and password are required.',
        ),
      ],
      verify: (_) {
        verifyNever(
          () => authRepository.login(
            username: any(named: 'username'),
            password: any(named: 'password'),
          ),
        );
      },
    );

    blocTest<AuthBloc, AuthState>(
      'login_onNetworkFailure_emitsLoginFailure',
      build: () {
        when(
          () => authRepository.login(
            username: any(named: 'username'),
            password: any(named: 'password'),
          ),
        ).thenAnswer((_) async => const Left(NetworkFailure('no internet')));
        return buildBloc();
      },
      act: (bloc) => bloc.add(
        const AuthLoginRequested(username: 'emilys', password: 'emilyspass'),
      ),
      expect: () => [
        const AuthState(status: AuthStatus.loginInProgress),
        const AuthState(
          status: AuthStatus.loginFailure,
          errorMessage: 'no internet',
        ),
      ],
    );
  });

  group('AuthLogoutRequested', () {
    blocTest<AuthBloc, AuthState>(
      'logout_clearsSessionAndEmitsUnauthenticated',
      build: () {
        when(() => authRepository.logout()).thenAnswer((_) async {});
        return buildBloc();
      },
      act: (bloc) => bloc.add(const AuthLogoutRequested()),
      expect: () => [const AuthState(status: AuthStatus.unauthenticated)],
      verify: (_) => verify(() => authRepository.logout()).called(1),
    );
  });
}

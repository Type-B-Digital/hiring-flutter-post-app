import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_post_app/core/blocs/auth_bloc/auth_bloc.dart';
import 'package:flutter_post_app/core/blocs/auth_bloc/auth_event.dart';
import 'package:flutter_post_app/core/blocs/auth_bloc/auth_state.dart';
import 'package:flutter_post_app/core/data/auth/APIs/auth_api_functions.dart';
import 'package:flutter_post_app/core/data/auth/repositories/auth_functions_repository.dart';
import 'package:flutter_post_app/core/exeptions/exceptions_and_errors.dart';
import 'package:flutter_post_app/core/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthFunctionsRepository {}

void main() {
  late MockAuthRepository mockAuthRepository;
  late AuthBloc authBloc;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    authBloc = AuthBloc(authRepository: mockAuthRepository);
  });

  tearDown(() {
    authBloc.close();
  });

  const tUser = User(
    id: 1,
    username: 'emilys',
    email: 'emily@json.com',
    firstName: 'Emily',
    lastName: 'Johnson',
    image: '',
    token: 'test_token',
  );

  group('AuthBloc', () {
    test('initialState_isAuthInitial', () {
      expect(authBloc.state, equals(AuthInitial()));
    });

    blocTest<AuthBloc, AuthState>(
      'authCheckRequested_withLoggedInUser_emitsAuthenticatedState',
      build: () {
        when(() => mockAuthRepository.getCurrentUser()).thenAnswer((_) async => tUser);
        return authBloc;
      },
      act: (bloc) => bloc.add(AuthCheckRequested()),
      expect: () => [
        AuthLoading(),
        const Authenticated(tUser),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'authCheckRequested_withNoUser_emitsUnauthenticatedState',
      build: () {
        when(() => mockAuthRepository.getCurrentUser()).thenAnswer((_) async => null);
        return authBloc;
      },
      act: (bloc) => bloc.add(AuthCheckRequested()),
      expect: () => [
        AuthLoading(),
        Unauthenticated(),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'authLoginRequested_withValidCredentials_emitsAuthenticatedState',
      build: () {
        when(() => mockAuthRepository.login(username: 'emilys', password: 'emilyspass'))
            .thenAnswer((_) async => tUser);
        return authBloc;
      },
      act: (bloc) => bloc.add(const AuthLoginRequested(username: 'emilys', password: 'emilyspass')),
      expect: () => [
        AuthLoading(),
        const Authenticated(tUser),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'authLoginRequested_withInvalidCredentials_emitsAuthFailureState',
      build: () {
        when(() => mockAuthRepository.login(username: any(named: 'username'), password: any(named: 'password')))
            .thenThrow(const AuthFailure('Invalid credentials'));
        return authBloc;
      },
      act: (bloc) => bloc.add(const AuthLoginRequested(username: 'wrong', password: 'wrong')),
      expect: () => [
        AuthLoading(),
        const AuthFailureState('Invalid credentials'),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'authLogoutRequested_clearsSession_emitsUnauthenticatedState',
      build: () {
        when(() => mockAuthRepository.logout()).thenAnswer((_) async {});
        return authBloc;
      },
      act: (bloc) => bloc.add(AuthLogoutRequested()),
      expect: () => [
        AuthLoading(),
        Unauthenticated(),
      ],
    );
  });
}

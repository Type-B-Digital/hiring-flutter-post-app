import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_bay/src/core/error/failures.dart';
import 'package:news_bay/src/feature/authentication/domain/repositories/auth_repository.dart';
import 'package:news_bay/src/feature/authentication/presentation/bloc/auth/auth_event.dart';
import 'package:news_bay/src/feature/authentication/presentation/bloc/auth/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;

  AuthBloc({required this.authRepository}) : super(const AuthState.initial()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.checking));
    final result = await authRepository.restoreSession();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          errorMessage: _messageFor(failure),
        ),
      ),
      (user) => emit(
        user != null
            ? state.copyWith(
                status: AuthStatus.authenticated,
                user: user,
                clearError: true,
              )
            : state.copyWith(
                status: AuthStatus.unauthenticated,
                clearError: true,
              ),
      ),
    );
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (event.username.trim().isEmpty || event.password.isEmpty) {
      emit(
        state.copyWith(
          status: AuthStatus.loginFailure,
          errorMessage: 'Username and password are required.',
        ),
      );
      return;
    }

    emit(state.copyWith(status: AuthStatus.loginInProgress, clearError: true));
    final result = await authRepository.login(
      username: event.username.trim(),
      password: event.password,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AuthStatus.loginFailure,
          errorMessage: _messageFor(failure),
        ),
      ),
      (user) => emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await authRepository.logout();
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  String _messageFor(Failure failure) => failure.message;
}

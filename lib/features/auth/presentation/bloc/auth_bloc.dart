import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:newsbay/core/error/result.dart';
import 'package:newsbay/features/auth/domain/usecases/get_cached_user_use_case.dart';
import 'package:newsbay/features/auth/domain/usecases/login_use_case.dart';
import 'package:newsbay/features/auth/domain/usecases/logout_use_case.dart';
import 'package:newsbay/features/auth/presentation/bloc/auth_event.dart';
import 'package:newsbay/features/auth/presentation/bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final GetCachedUserUseCase getCachedUserUseCase;
  final LogoutUseCase logoutUseCase;

  AuthBloc({
    required this.loginUseCase,
    required this.getCachedUserUseCase,
    required this.logoutUseCase,
  }) : super(const AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthLoginRequested>(_onAuthLoginRequested);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);
  }

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result = await getCachedUserUseCase();
    switch (result) {
      case Success(data: final user):
        if (user != null) {
          emit(AuthAuthenticated(user: user));
        } else {
          emit(const AuthUnauthenticated());
        }
      case Err():
        emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onAuthLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result = await loginUseCase(
      username: event.username,
      password: event.password,
    );
    switch (result) {
      case Success(data: final user):
        emit(AuthAuthenticated(user: user));
      case Err(failure: final failure):
        emit(AuthFailure(message: failure.message));
    }
  }

  Future<void> _onAuthLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result = await logoutUseCase();
    switch (result) {
      case Success():
        emit(const AuthUnauthenticated());
      case Err(failure: final failure):
        emit(AuthFailure(message: failure.message));
    }
  }
}

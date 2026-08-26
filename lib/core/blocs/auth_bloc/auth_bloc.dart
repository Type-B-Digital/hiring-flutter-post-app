import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/auth/repositories/auth_functions_repository.dart';
import '../../exeptions/exceptions_and_errors.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthFunctionsRepository authRepository;

  /// Constructor initializes the default initial state [AuthInitial]
  /// and registers event handler methods for each type of [AuthEvent].
  AuthBloc({required this.authRepository}) : super(AuthInitial()) {
    // Maps [AuthCheckRequested] event -> [_onAuthCheckRequested] handler
    on<AuthCheckRequested>(_onAuthCheckRequested);

    // Maps [AuthLoginRequested] event -> [_onAuthLoginRequested] handler
    on<AuthLoginRequested>(_onAuthLoginRequested);

    // Maps [AuthLogoutRequested] event -> [_onAuthLogoutRequested] handler
    on<AuthLogoutRequested>(_onAuthLogoutRequested);
  }

  /// Handler for [AuthCheckRequested].
  /// Checks if a valid session exists in secure storage on app launch.
  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    // 1. Emit loading state so UI can show splash / spinner.
    emit(AuthLoading());
    try {
      // 2. Fetch stored session user via repository.
      final user = await authRepository.getCurrentUser();
      if (user != null) {
        // 3. Valid user found -> transition to Authenticated state.
        emit(Authenticated(user));
      } else {
        // 4. No session found -> transition to Unauthenticated state.
        emit(Unauthenticated());
      }
    } catch (e) {
      // If fetching cached session fails, default to Unauthenticated.
      emit(Unauthenticated());
    }
  }

  /// Handler for [AuthLoginRequested].
  /// Processes credentials supplied by the user on the Login screen.
  Future<void> _onAuthLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    // 1. Emit loading state to disable UI buttons and display loading indicator.
    emit(AuthLoading());
    try {
      // 2. Delegate authenticating call to the repository layer.
      final user = await authRepository.login(
        username: event.username,
        password: event.password,
      );
      // 3. Login successful -> transition to Authenticated state with user data.
      emit(Authenticated(user));
    } on Failure catch (f) {
      // 4. Handle domain-level Failures (e.g. invalid credentials or server errors).
      emit(AuthFailureState(f.message));
    } catch (e) {
      // 5. Catch unexpected unexpected errors and inform the user cleanly.
      emit(AuthFailureState('Unexpected error: ${e.toString()}'));
    }
  }

  /// Handler for [AuthLogoutRequested].
  /// Clears stored credentials and logs the user out.
  Future<void> _onAuthLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      // Clear token and cached user data from secure storage
      await authRepository.logout();
    } catch (_) {
      // Log errors if necessary, but proceed to log out locally
    }
    // Transition state to Unauthenticated so UI navigates back to Login screen
    emit(Unauthenticated());
  }
}


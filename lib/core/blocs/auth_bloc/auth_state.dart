import 'package:equatable/equatable.dart';
import '../../models/user_model.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class Authenticated extends AuthState {
  final User user;

  const Authenticated(this.user);

  @override
  List<Object?> get props => [user];
}

/// Emitted when no active session exists or when the user logs out.
/// UI displays the login screen when this state is active.
class Unauthenticated extends AuthState {}

/// Emitted when authentication fails (e.g. invalid credentials or network error).
/// UI displays an error message or snackbar when this state occurs.
class AuthFailureState extends AuthState {
  final String message;

  const AuthFailureState(this.message);

  @override
  List<Object?> get props => [message];
}

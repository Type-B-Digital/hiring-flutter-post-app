import 'package:equatable/equatable.dart';

// ============================================================================
// BLoC CONCEPT: EVENTS
// ============================================================================
// Events represent input signals emitted by the UI (e.g. user interactions,
// timer triggers, or initial app startup checks).
//
// The [AuthBloc] receives these events and processes them asynchronously to output new States.
//
// Extending [Equatable] allows Flutter BLoC to perform value-based equality comparison.
// If two event instances have identical properties, Flutter BLoC recognizes them as equal.

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  /// [props] specifies the list of properties used to determine if two events are equal.
  @override
  List<Object?> get props => [];
}

/// Dispatched on application startup to check if a user is already logged in (cached locally).
class AuthCheckRequested extends AuthEvent {}

/// Dispatched when the user fills out the login form and clicks the "Login" button.
/// Passes the entered [username] and [password] to the BLoC.
class AuthLoginRequested extends AuthEvent {
  final String username;
  final String password;

  const AuthLoginRequested({required this.username, required this.password});

  /// Including [username] and [password] in [props] ensures BLoC compares instances by their values.
  @override
  List<Object?> get props => [username, password];
}

/// Dispatched when the user clicks the "Logout" button in the app.
class AuthLogoutRequested extends AuthEvent {}


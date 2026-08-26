import 'package:equatable/equatable.dart';

class ServerException implements Exception {
  final String message;
  final int? statusCode;

  const ServerException({required this.message, this.statusCode});

  @override
  String toString() => 'ServerException(statusCode: $statusCode, message: $message)';
}

/// Thrown when there is no internet connection or socket timeout occurs.
class NetworkException implements Exception {
  final String message;

  const NetworkException([this.message = 'No internet connection or network failure']);

  @override
  String toString() => 'NetworkException($message)';
}

/// Thrown when authentication credentials are bad (400) or token expires (401).
class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => 'AuthException($message)';
}

/// Thrown when local secure storage fails to read or write cached data.
class SecureStorageException implements Exception {
  final String message;

  const SecureStorageException(this.message);

  @override
  String toString() => 'CacheException($message)';
}

abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

/// Represents a failure originating from backend server endpoints.
class ServerFailure extends Failure {
  final int? statusCode;

  const ServerFailure({required String message, this.statusCode}) : super(message);

  @override
  List<Object?> get props => [message, statusCode];
}

/// Represents network connectivity failures (offline status, DNS failure).
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Please check your internet connection and try again.']);
}

/// Represents authentication failures (incorrect password, expired session).
class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

/// Represents cache failures (failed to read or write disk storage).
class CacheFailure extends Failure {
  const CacheFailure(super.message);
}



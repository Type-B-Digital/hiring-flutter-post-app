import 'package:equatable/equatable.dart';
import 'package:newsbay/core/constants/app_strings.dart';

abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  final int? statusCode;

  const ServerFailure({
    String message = AppStrings.errorServer,
    this.statusCode,
  }) : super(message);

  @override
  List<Object?> get props => [message, statusCode];
}

class CacheFailure extends Failure {
  const CacheFailure({
    String message = AppStrings.errorCache,
  }) : super(message);
}

class NetworkFailure extends Failure {
  const NetworkFailure({
    String message = AppStrings.errorNetwork,
  }) : super(message);
}

class InvalidCredentialsFailure extends Failure {
  const InvalidCredentialsFailure({
    String message = AppStrings.errorInvalidCredentials,
  }) : super(message);
}

import 'package:equatable/equatable.dart';
import 'package:newsbay/core/error/failures.dart';

sealed class Result<T> extends Equatable {
  const Result();

  bool get isSuccess => this is Success<T>;

  bool get isError => this is Err<T>;

  T? get dataOrNull => switch (this) {
    Success(:final data) => data,
    Err() => null,
  };

  Failure? get failureOrNull => switch (this) {
    Success() => null,
    Err(:final failure) => failure,
  };
}

final class Success<T> extends Result<T> {
  final T data;

  const Success(this.data);

  @override
  List<Object?> get props => [data];

  @override
  String toString() => 'Success($data)';
}

final class Err<T> extends Result<T> {
  final Failure failure;

  const Err(this.failure);

  @override
  List<Object?> get props => [failure];

  @override
  String toString() => 'Err($failure)';
}

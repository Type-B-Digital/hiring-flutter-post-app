abstract class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => '$runtimeType: $message';
}

class CacheException extends AppException {
  const CacheException({required String message}) : super(message);
}


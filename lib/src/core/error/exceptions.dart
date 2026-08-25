class ServerException implements Exception {
  final String message;
  final int? statusCode;

  ServerException(this.message, {this.statusCode});
}

class UnauthorizedException implements Exception {
  final String message;

  UnauthorizedException([this.message = 'Invalid username or password.']);
}

class NetworkException implements Exception {
  final String message;

  NetworkException([this.message = 'No internet connection.']);
}

class CacheException implements Exception {
  final String message;

  CacheException([this.message = 'Local storage error.']);
}

class ParsingException implements Exception {
  final String message;

  ParsingException([this.message = 'Unable to parse response.']);
}

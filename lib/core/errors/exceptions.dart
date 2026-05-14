/// Exceptions thrown by data sources before being mapped to user-facing errors.

class ServerException implements Exception {
  final int statusCode;
  final String message;
  const ServerException(this.statusCode, this.message);

  @override
  String toString() => 'ServerException($statusCode): $message';
}

class NetworkException implements Exception {
  final String message;
  const NetworkException(this.message);

  @override
  String toString() => 'NetworkException: $message';
}

class ApiKeyException implements Exception {
  final String message;
  const ApiKeyException([this.message = 'Invalid or missing API key.']);

  @override
  String toString() => 'ApiKeyException: $message';
}

class RateLimitException implements Exception {
  final String message;
  const RateLimitException([this.message = 'Rate limit reached. Please slow down.']);

  @override
  String toString() => 'RateLimitException: $message';
}

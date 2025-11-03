class ServerException implements Exception {
  final String message;
  const ServerException(this.message);
}

class CacheException implements Exception {
  final String message;
  const CacheException(this.message);
}

class NetworkException implements Exception {
  final String message;
  const NetworkException(this.message);
}

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);
}

class ImagePickException implements Exception {
  final String message;
  const ImagePickException(this.message);
}

class AppFirebaseException implements Exception {
  final String message;
  const AppFirebaseException(this.message);
}
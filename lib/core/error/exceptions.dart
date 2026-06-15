/// Data-layer exceptions, mapped to Failures inside repositories.
class AuthCancelledException implements Exception {
  const AuthCancelledException();
}

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);
}

class ServerException implements Exception {
  final String message;
  const ServerException(this.message);
}

/// Domain-level failures. No framework imports so the domain stays portable.
sealed class Failure {
  final String message;
  const Failure(this.message);
}

class AuthFailure extends Failure { const AuthFailure(super.message); }
class NetworkFailure extends Failure { const NetworkFailure(super.message); }
class ServerFailure extends Failure { const ServerFailure(super.message); }
class ValidationFailure extends Failure { const ValidationFailure(super.message); }
class PermissionFailure extends Failure { const PermissionFailure(super.message); }

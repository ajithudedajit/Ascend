import 'package:flutter/foundation.dart';

/// Centralized logger. Logs events only, never PII (no email, token, or uid).
/// In production, forward events to a monitoring sink.
class SecureLogger {
  const SecureLogger();

  void event(String name, [Map<String, Object?> data = const {}]) {
    if (kDebugMode) {
      debugPrint('[event] $name $data');
    }
  }

  void error(String name, Object error, [StackTrace? st]) {
    if (kDebugMode) {
      debugPrint('[error] $name: $error');
    }
  }
}

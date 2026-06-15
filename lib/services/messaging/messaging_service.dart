import 'package:firebase_messaging/firebase_messaging.dart';

import '../logging/secure_logger.dart';

/// Wraps FCM: requests permission and exposes the device token for targeting.
/// Token persistence/registration to the backend happens via a callable so
/// tokens are scoped to the authenticated user server-side.
class MessagingService {
  MessagingService({FirebaseMessaging? messaging, SecureLogger log = const SecureLogger()})
      : _messaging = messaging ?? FirebaseMessaging.instance,
        _log = log;

  final FirebaseMessaging _messaging;
  final SecureLogger _log;

  Future<void> init() async {
    final settings = await _messaging.requestPermission();
    _log.event('fcm.permission', {'status': settings.authorizationStatus.name});
  }

  Future<String?> deviceToken() => _messaging.getToken();

  Stream<String> onTokenRefresh() => _messaging.onTokenRefresh;
}

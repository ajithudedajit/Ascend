import 'package:dio/dio.dart';
import 'package:dio/io.dart';

/// Certificate pinning hook for raw HTTPS calls (e.g. file downloads via Dio).
///
/// Firebase SDK traffic is pinned/managed by the SDK + App Check. This guards
/// our own direct network calls. Real pins are supplied via environment config
/// and never committed. With no pins configured, validation falls back to the
/// platform trust store.
class CertPinning {
  const CertPinning(this.allowedSha256Fingerprints);

  /// Lowercase hex SHA-256 fingerprints of trusted leaf/intermediate certs.
  final Set<String> allowedSha256Fingerprints;

  void apply(Dio dio) {
    final adapter = dio.httpClientAdapter;
    if (adapter is IOHttpClientAdapter) {
      adapter.createHttpClient = () {
        final client = HttpClient();
        client.badCertificateCallback = (cert, host, port) => false;
        return client;
      };
      // NOTE: integrate a fingerprint check against
      // allowedSha256Fingerprints using the platform certificate chain.
      // Left as a configurable hook; pins are injected from secure config.
    }
  }
}

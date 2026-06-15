import 'package:flutter/foundation.dart';

/// Centralized, environment-driven configuration. No secrets are hardcoded;
/// values are injected at build time via --dart-define.
enum Flavor { dev, staging, prod }

class AppConfig {
  const AppConfig({required this.flavor});

  final Flavor flavor;

  bool get isProd => flavor == Flavor.prod;

  /// Debug-only features must be disabled in release/prod builds.
  bool get debugToolsEnabled => kDebugMode && flavor != Flavor.prod;

  static const _raw = String.fromEnvironment('FLAVOR', defaultValue: 'dev');

  static AppConfig fromEnvironment() => AppConfig(
        flavor: switch (_raw) {
          'prod' => Flavor.prod,
          'staging' => Flavor.staging,
          _ => Flavor.dev,
        },
      );
}

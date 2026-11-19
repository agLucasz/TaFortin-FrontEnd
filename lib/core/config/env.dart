import 'package:flutter/foundation.dart';

abstract final class Env {
  static const _apiBaseUrlOverride = String.fromEnvironment('API_BASE_URL');

  /// URL base da API. Pode ser sobrescrita com
  /// `--dart-define=API_BASE_URL=http://host:porta/api/`.
  static String get apiBaseUrl {
    if (_apiBaseUrlOverride.isNotEmpty) {
      return _apiBaseUrlOverride;
    }

    // O emulador Android enxerga a máquina host pelo IP 10.0.2.2.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5013/api/';
    }

    return 'http://localhost:5013/api/';
  }
}

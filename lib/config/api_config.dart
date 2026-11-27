import 'package:flutter/foundation.dart';

class ApiConfig {
  /// Retorna la URL base adecuada según la plataforma:
  /// - Chrome / Web / Windows / Linux / macOS: http://localhost:8080
  /// - Emulador Android: http://10.0.2.2:8080 (apunta al localhost de tu PC)
  /// Si pruebas en celular físico, reemplaza por la IP local de tu PC (ej. http://192.168.1.X:8080).
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8080';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  static String get usuariosUrl => '$baseUrl/api/usuarios';
  static String get monedasUrl => '$baseUrl/api/monedas';
}

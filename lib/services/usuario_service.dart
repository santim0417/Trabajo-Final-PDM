import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class UsuarioService {
  /// Consume GET /api/usuarios/validar/{nombreUsuario}/{clave}
  /// Retorna el token de seguridad devuelto por la API.
  Future<String> validarUsuario(String nombreUsuario, String clave) async {
    final usuarioEncoded = Uri.encodeComponent(nombreUsuario.trim());
    final claveEncoded = Uri.encodeComponent(clave.trim());
    final url = Uri.parse(
      '${ApiConfig.usuariosUrl}/validar/$usuarioEncoded/$claveEncoded',
    );

    final response = await http.get(
      url,
      headers: {
        'Accept': 'application/json, text/plain, */*',
      },
    ).timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final body = utf8.decode(response.bodyBytes).trim();
      if (body.isEmpty) {
        throw Exception('La API respondió sin token.');
      }

      if (body.startsWith('{')) {
        final Map<String, dynamic> data = jsonDecode(body);
        final token = data['token'] ??
            data['accessToken'] ??
            data['jwt'] ??
            data['claveToken'];
        if (token != null && token.toString().trim().isNotEmpty) {
          return token.toString().trim();
        }
        throw Exception(
          'Credenciales inválidas o token no encontrado en la respuesta.',
        );
      }

      return body.replaceAll('"', '').trim();
    } else if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception('Usuario o clave incorrectos.');
    } else {
      throw Exception(
        'Error al autenticar (Código ${response.statusCode}): ${response.body}',
      );
    }
  }
}

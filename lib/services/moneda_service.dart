import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/moneda.dart';
import '../models/cambio_moneda.dart';
import '../models/periodo_request.dart';

class MonedaService {
  Map<String, String> _buildHeaders(String token) {
    final cleanToken = token.startsWith('Bearer ') ? token : 'Bearer $token';
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': cleanToken,
    };
  }

  /// Consume GET /api/monedas/listar enviando el token de seguridad
  Future<List<Moneda>> listarMonedas(String token) async {
    final url = Uri.parse('${ApiConfig.monedasUrl}/listar');

    final response = await http
        .get(url, headers: _buildHeaders(token))
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is List) {
        return decoded
            .map((item) => Moneda.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      }
      throw Exception('Formato inesperado al listar monedas.');
    } else if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception('Token inválido o expirado al listar monedas.');
    } else {
      throw Exception(
        'Error al obtener monedas (Código ${response.statusCode}): ${response.body}',
      );
    }
  }

  /// Consume POST /api/monedas/listarporperiodo enviando el token y el período
  Future<List<CambioMoneda>> listarCambiosPorPeriodo({
    required String token,
    required int idMoneda,
    required String desde,
    required String hasta,
  }) async {
    final url = Uri.parse('${ApiConfig.monedasUrl}/listarporperiodo');
    final requestBody = PeriodoRequest(
      idMoneda: idMoneda,
      desde: desde,
      hasta: hasta,
    );

    final response = await http
        .post(
          url,
          headers: _buildHeaders(token),
          body: jsonEncode(requestBody.toJson()),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is List) {
        return decoded
            .map((item) =>
                CambioMoneda.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      }
      throw Exception('Formato inesperado al consultar cambios por período.');
    } else if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception('Token inválido o expirado al consultar cambios.');
    } else {
      throw Exception(
        'Error al consultar cambios (Código ${response.statusCode}): ${response.body}',
      );
    }
  }
}

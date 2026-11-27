class PeriodoRequest {
  final int idMoneda;
  final String desde;
  final String hasta;

  PeriodoRequest({
    required this.idMoneda,
    required this.desde,
    required this.hasta,
  });

  Map<String, dynamic> toJson() {
    return {
      'idMoneda': idMoneda,
      'desde': desde,
      'hasta': hasta,
    };
  }
}

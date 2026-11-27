class CambioMoneda {
  final String fecha;
  final double valor;

  CambioMoneda({
    required this.fecha,
    required this.valor,
  });

  factory CambioMoneda.fromJson(Map<String, dynamic> json) {
    String rawFecha = (json['fecha'] ?? '').toString();
    if (rawFecha.contains('T')) {
      rawFecha = rawFecha.split('T').first;
    }

    final dynamic rawValor = json['valor'] ?? json['cambio'] ?? 0;
    double parsedValor = 0.0;
    if (rawValor is num) {
      parsedValor = rawValor.toDouble();
    } else {
      parsedValor = double.tryParse(rawValor.toString()) ?? 0.0;
    }

    return CambioMoneda(
      fecha: rawFecha,
      valor: parsedValor,
    );
  }
}

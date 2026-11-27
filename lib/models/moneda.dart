class Moneda {
  final int id;
  final String nombre;
  final String sigla;
  final String? simbolo;
  final String? emisor;

  Moneda({
    required this.id,
    required this.nombre,
    required this.sigla,
    this.simbolo,
    this.emisor,
  });

  factory Moneda.fromJson(Map<String, dynamic> json) {
    return Moneda(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      nombre: (json['moneda'] ?? json['nombre'] ?? '').toString(),
      sigla: (json['sigla'] ?? '').toString(),
      simbolo: json['simbolo']?.toString(),
      emisor: (json['emisor'] ?? json['pais'])?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'moneda': nombre,
      'sigla': sigla,
      if (simbolo != null) 'simbolo': simbolo,
      if (emisor != null) 'emisor': emisor,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Moneda && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => nombre;
}

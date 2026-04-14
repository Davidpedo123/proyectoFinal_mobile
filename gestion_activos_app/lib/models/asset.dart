class Asset {
  final int? id;
  final String serial;
  final String modelo;
  final DateTime fechaRegistro;
  String categoria;
  String estado;
  String movimiento; // 'Entrada' or 'Salida'
  String departamento;
  String usuarioAsignado;

  Asset({
    this.id,
    required this.serial,
    required this.modelo,
    required this.fechaRegistro,
    this.categoria = 'Sin categoría',
    this.estado = 'Registrado',
    this.movimiento = 'Entrada',
    this.departamento = '',
    this.usuarioAsignado = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'serial': serial,
        'modelo': modelo,
        'fechaRegistro': fechaRegistro.toIso8601String(),
        'categoria': categoria,
        'estado': estado,
        'movimiento': movimiento,
        'departamento': departamento,
        'usuarioAsignado': usuarioAsignado,
      };

  factory Asset.fromJson(Map<String, dynamic> json) => Asset(
        id: json['id'] as int?,
        serial: json['serial'] as String,
        modelo: json['modelo'] as String,
        fechaRegistro: DateTime.parse(json['fechaRegistro'] as String),
        categoria: json['categoria'] as String? ?? 'Sin categoría',
        estado: json['estado'] as String? ?? 'Registrado',
        movimiento: json['movimiento'] as String? ?? 'Entrada',
        departamento: json['departamento'] as String? ?? '',
        usuarioAsignado: json['usuarioAsignado'] as String? ?? '',
      );

  /// Conversion for SQLite storage
  Map<String, dynamic> toMap() => {
        'id': id,
        'serial': serial,
        'modelo': modelo,
        'fechaRegistro': fechaRegistro.toIso8601String(),
        'categoria': categoria,
        'estado': estado,
        'movimiento': movimiento,
        'departamento': departamento,
        'usuarioAsignado': usuarioAsignado,
      };

  /// Create from SQLite row
  factory Asset.fromMap(Map<String, dynamic> map) => Asset(
        id: map['id'] as int?,
        serial: map['serial'] as String,
        modelo: map['modelo'] as String,
        fechaRegistro: DateTime.parse(map['fechaRegistro'] as String),
        categoria: map['categoria'] as String? ?? 'Sin categoría',
        estado: map['estado'] as String? ?? 'Registrado',
        movimiento: map['movimiento'] as String? ?? 'Entrada',
        departamento: map['departamento'] as String? ?? '',
        usuarioAsignado: map['usuarioAsignado'] as String? ?? '',
      );

  Asset copyWith({
    int? id,
    String? serial,
    String? modelo,
    DateTime? fechaRegistro,
    String? categoria,
    String? estado,
    String? movimiento,
    String? departamento,
    String? usuarioAsignado,
  }) {
    return Asset(
      id: id ?? this.id,
      serial: serial ?? this.serial,
      modelo: modelo ?? this.modelo,
      fechaRegistro: fechaRegistro ?? this.fechaRegistro,
      categoria: categoria ?? this.categoria,
      estado: estado ?? this.estado,
      movimiento: movimiento ?? this.movimiento,
      departamento: departamento ?? this.departamento,
      usuarioAsignado: usuarioAsignado ?? this.usuarioAsignado,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Asset && runtimeType == other.runtimeType && serial == other.serial;

  @override
  int get hashCode => serial.hashCode;
}
/// Modelo de movimiento del sistema de auditoría de activos tecnológicos.
///
/// Representa un registro inmutable en la tabla TI_Movimientos.
/// Cada movimiento documenta una acción sobre un activo: entrada,
/// salida, asignación o retiro.
class Movement {
  final int? id;
  final String tipoMovimiento; // 'Entrada', 'Salida', 'Asignacion', 'Retiro'
  final String serial;
  final String modelo;
  final String usuarioSistema;
  final DateTime fechaHora;
  final String ipOrigen;
  final String observaciones;

  /// Tipos de movimiento válidos.
  static const List<String> tiposValidos = [
    'Entrada',
    'Salida',
    'Asignacion',
    'Retiro',
  ];

  Movement({
    this.id,
    required this.tipoMovimiento,
    required this.serial,
    required this.modelo,
    required this.usuarioSistema,
    required this.fechaHora,
    this.ipOrigen = '',
    this.observaciones = '',
  }) {
    if (!tiposValidos.contains(tipoMovimiento)) {
      throw ArgumentError(
        'Tipo de movimiento inválido: "$tipoMovimiento". '
        'Valores permitidos: ${tiposValidos.join(', ')}',
      );
    }
  }

  /// Conversión a JSON para comunicación con la API.
  Map<String, dynamic> toJson() => {
        'id': id,
        'tipo_movimiento': tipoMovimiento,
        'serial': serial,
        'modelo': modelo,
        'usuario_sistema': usuarioSistema,
        'fecha_hora': fechaHora.toIso8601String(),
        'ip_origen': ipOrigen,
        'observaciones': observaciones,
      };

  /// Creación desde respuesta JSON de la API.
  factory Movement.fromJson(Map<String, dynamic> json) {
    return Movement(
      id: json['id'] as int?,
      tipoMovimiento: json['tipo_movimiento'] as String? ??
          json['tipoMovimiento'] as String? ??
          'Entrada',
      serial: json['serial'] as String? ?? '',
      modelo: json['modelo'] as String? ?? '',
      usuarioSistema: json['usuario_sistema'] as String? ??
          json['usuarioSistema'] as String? ??
          '',
      fechaHora: json['fecha_hora'] != null
          ? DateTime.parse(json['fecha_hora'] as String)
          : json['fechaHora'] != null
              ? DateTime.parse(json['fechaHora'] as String)
              : DateTime.now(),
      ipOrigen: json['ip_origen'] as String? ??
          json['ipOrigen'] as String? ??
          '',
      observaciones: json['observaciones'] as String? ?? '',
    );
  }

  /// Conversión a Map para almacenamiento local en SQLite.
  Map<String, dynamic> toMap() => {
        'id': id,
        'tipo_movimiento': tipoMovimiento,
        'serial': serial,
        'modelo': modelo,
        'usuario_sistema': usuarioSistema,
        'fecha_hora': fechaHora.toIso8601String(),
        'ip_origen': ipOrigen,
        'observaciones': observaciones,
      };

  /// Creación desde fila de SQLite.
  factory Movement.fromMap(Map<String, dynamic> map) {
    return Movement(
      id: map['id'] as int?,
      tipoMovimiento: map['tipo_movimiento'] as String? ??
          map['tipoMovimiento'] as String? ??
          'Entrada',
      serial: map['serial'] as String? ?? '',
      modelo: map['modelo'] as String? ?? '',
      usuarioSistema: map['usuario_sistema'] as String? ??
          map['usuarioSistema'] as String? ??
          '',
      fechaHora: map['fecha_hora'] != null
          ? DateTime.parse(map['fecha_hora'] as String)
          : map['fechaHora'] != null
              ? DateTime.parse(map['fechaHora'] as String)
              : DateTime.now(),
      ipOrigen: map['ip_origen'] as String? ??
          map['ipOrigen'] as String? ??
          '',
      observaciones: map['observaciones'] as String? ?? '',
    );
  }

  /// Crea una copia del movimiento con los campos proporcionados reemplazados.
  /// Al ser un registro de auditoría, la copia permite crear variantes
  /// pero el registro original no debe ser modificado.
  Movement copyWith({
    int? id,
    String? tipoMovimiento,
    String? serial,
    String? modelo,
    String? usuarioSistema,
    DateTime? fechaHora,
    String? ipOrigen,
    String? observaciones,
  }) {
    return Movement(
      id: id ?? this.id,
      tipoMovimiento: tipoMovimiento ?? this.tipoMovimiento,
      serial: serial ?? this.serial,
      modelo: modelo ?? this.modelo,
      usuarioSistema: usuarioSistema ?? this.usuarioSistema,
      fechaHora: fechaHora ?? this.fechaHora,
      ipOrigen: ipOrigen ?? this.ipOrigen,
      observaciones: observaciones ?? this.observaciones,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Movement &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          serial == other.serial &&
          fechaHora == other.fechaHora;

  @override
  int get hashCode => Object.hash(id, serial, fechaHora);

  @override
  String toString() =>
      'Movement(id: $id, tipo: $tipoMovimiento, serial: $serial, fecha: $fechaHora)';
}
/// Simple local user for session tracking.
/// No LDAP — just stores who is using the app.
class User {
  final int? id;
  final String username;
  final String nombre;
  final String rol; // 'Tecnico' or 'Administrador'
  final bool activo;
  final DateTime? ultimoAcceso;

  User({
    this.id,
    required this.username,
    required this.nombre,
    this.rol = 'Tecnico',
    this.activo = true,
    this.ultimoAcceso,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'nombre': nombre,
        'rol': rol,
        'activo': activo,
        'ultimoAcceso': ultimoAcceso?.toIso8601String(),
      };

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as int?,
        username: json['username'] as String,
        nombre: json['nombre'] as String? ?? '',
        rol: json['rol'] as String? ?? 'Tecnico',
        activo: json['activo'] as bool? ?? true,
        ultimoAcceso: json['ultimoAcceso'] != null
            ? DateTime.parse(json['ultimoAcceso'] as String)
            : null,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'username': username,
        'nombre': nombre,
        'rol': rol,
        'activo': activo ? 1 : 0,
        'ultimoAcceso': ultimoAcceso?.toIso8601String(),
      };

  factory User.fromMap(Map<String, dynamic> map) => User(
        id: map['id'] as int?,
        username: map['username'] as String,
        nombre: map['nombre'] as String? ?? '',
        rol: map['rol'] as String? ?? 'Tecnico',
        activo: (map['activo'] as int?) == 1,
        ultimoAcceso: map['ultimoAcceso'] != null
            ? DateTime.parse(map['ultimoAcceso'] as String)
            : null,
      );

  User copyWith({
    int? id,
    String? username,
    String? nombre,
    String? rol,
    bool? activo,
    DateTime? ultimoAcceso,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      nombre: nombre ?? this.nombre,
      rol: rol ?? this.rol,
      activo: activo ?? this.activo,
      ultimoAcceso: ultimoAcceso ?? this.ultimoAcceso,
    );
  }

  bool get esAdministrador => rol == 'Administrador';
  bool get esTecnico => rol == 'Tecnico';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is User && runtimeType == other.runtimeType && username == other.username;

  @override
  int get hashCode => username.hashCode;
}
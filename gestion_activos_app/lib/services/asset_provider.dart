import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/asset.dart';
import '../models/movement.dart';
import 'database_helper.dart';

/// Current user session (local, no LDAP).
class SessionUser {
  final String username;
  final String nombre;
  final String rol; // 'Tecnico' or 'Administrador'

  const SessionUser({
    required this.username,
    required this.nombre,
    this.rol = 'Tecnico',
  });

  bool get esAdministrador => rol == 'Administrador';

  static const SessionUser defaultUser = SessionUser(
    username: 'tecnico',
    nombre: 'Técnico de Campo',
    rol: 'Tecnico',
  );
}

class AssetProvider extends ChangeNotifier {
  static const String _userKey = 'session_username';
  static const String _userNameKey = 'session_nombre';
  static const String _userRolKey = 'session_rol';

  final List<Asset> _assets = [];
  final List<Movement> _movements = [];
  SessionUser _currentUser = SessionUser.defaultUser;
  bool _initialized = false;
  bool _isLoading = false;
  String? _error;

  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<Asset> get assets => List.unmodifiable(_assets);
  List<Movement> get movements => List.unmodifiable(_movements);
  SessionUser get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Stats
  int get totalAssets => _assets.length;
  int get entradasCount => _assets.where((a) => a.movimiento == 'Entrada').length;
  int get salidasCount => _assets.where((a) => a.movimiento == 'Salida').length;

  /// Initialize the provider: load session, data.
  Future<void> init() async {
    if (_initialized) return;
    _setLoading(true);
    try {
      await _loadSession();
      await _loadAssets();
      await _loadMovements();
    } finally {
      _initialized = true;
      _setLoading(false);
    }
  }

  // ========== Session Management ==========

  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString(_userKey) ?? 'tecnico';
    final nombre = prefs.getString(_userNameKey) ?? 'Técnico de Campo';
    final rol = prefs.getString(_userRolKey) ?? 'Tecnico';
    _currentUser = SessionUser(username: username, nombre: nombre, rol: rol);
  }

  Future<void> setSessionUser(String username, String nombre, String rol) async {
    _currentUser = SessionUser(username: username, nombre: nombre, rol: rol);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, username);
    await prefs.setString(_userNameKey, nombre);
    await prefs.setString(_userRolKey, rol);
    notifyListeners();
  }

  // ========== Assets ==========

  Future<void> _loadAssets() async {
    _assets.clear();
    final dbAssets = await _dbHelper.getAllAssets();
    _assets.addAll(dbAssets);
    notifyListeners();
  }

  /// Add an asset and register its movement.
  Future<void> addAsset(Asset asset) async {
    if (await _dbHelper.assetExists(asset.serial)) return;
    final saved = await _dbHelper.insertAsset(asset);
    _assets.insert(0, saved);

    // Register the movement
    await _registerMovement(
      tipoMovimiento: asset.movimiento,
      serial: asset.serial,
      modelo: asset.modelo,
      observaciones: 'Registro inicial de activo',
    );

    notifyListeners();
  }

  /// Remove an asset and register the movement.
  Future<void> removeAsset(String serial) async {
    final asset = _assets.where((a) => a.serial == serial).firstOrNull;
    if (asset == null) return;

    await _dbHelper.deleteAssetBySerial(serial);
    _assets.removeWhere((a) => a.serial == serial);

    await _registerMovement(
      tipoMovimiento: 'Retiro',
      serial: serial,
      modelo: asset.modelo,
      observaciones: 'Activo eliminado del sistema',
    );

    notifyListeners();
  }

  /// Update an existing asset and register the movement if movimiento changed.
  Future<void> updateAsset(Asset updated) async {
    final oldAsset = _assets.where((a) => a.serial == updated.serial).firstOrNull;

    await _dbHelper.updateAsset(updated);
    final idx = _assets.indexWhere((a) => a.serial == updated.serial);
    if (idx >= 0) {
      _assets[idx] = updated;

      // If movimiento changed, register a movement
      if (oldAsset != null && oldAsset.movimiento != updated.movimiento) {
        await _registerMovement(
          tipoMovimiento: updated.movimiento,
          serial: updated.serial,
          modelo: updated.modelo,
          observaciones: 'Cambio de movimiento: ${oldAsset.movimiento} → ${updated.movimiento}',
        );
      }
    }
    notifyListeners();
  }

  /// Look up an asset by serial number.
  Future<Asset?> findBySerial(String serial) async {
    final match = _assets.where((a) => a.serial == serial).firstOrNull;
    if (match != null) return match;
    return await _dbHelper.getAssetBySerial(serial);
  }

  /// Search assets by query string.
  List<Asset> searchAssets(String query) {
    if (query.isEmpty) return assets;
    final q = query.toLowerCase();
    return _assets.where((a) {
      return a.serial.toLowerCase().contains(q) ||
          a.modelo.toLowerCase().contains(q) ||
          a.categoria.toLowerCase().contains(q) ||
          a.departamento.toLowerCase().contains(q) ||
          a.usuarioAsignado.toLowerCase().contains(q);
    }).toList();
  }

  /// Get movements for a specific asset.
  List<Movement> getMovementsForAsset(String serial) {
    return _movements.where((m) => m.serial == serial).toList();
  }

  // ========== Movements ==========

  Future<void> _loadMovements() async {
    _movements.clear();
    final dbMovements = await _dbHelper.getAllMovements();
    _movements.addAll(dbMovements);
    notifyListeners();
  }

  /// Register a new movement and persist it.
  Future<void> _registerMovement({
    required String tipoMovimiento,
    required String serial,
    required String modelo,
    String observaciones = '',
  }) async {
    final movement = Movement(
      tipoMovimiento: tipoMovimiento,
      serial: serial,
      modelo: modelo,
      usuarioSistema: _currentUser.username,
      fechaHora: DateTime.now(),
      observaciones: observaciones,
    );
    final saved = await _dbHelper.insertMovement(movement);
    _movements.insert(0, saved);
    notifyListeners();
  }

  /// Register an assignment (Asignacion) movement.
  Future<void> assignAsset(Asset asset, String usuarioAsignado, String departamento) async {
    final updated = asset.copyWith(
      usuarioAsignado: usuarioAsignado,
      departamento: departamento,
      estado: 'Asignado',
    );
    await _dbHelper.updateAsset(updated);
    final idx = _assets.indexWhere((a) => a.serial == updated.serial);
    if (idx >= 0) {
      _assets[idx] = updated;
    }

    await _registerMovement(
      tipoMovimiento: 'Asignacion',
      serial: asset.serial,
      modelo: asset.modelo,
      observaciones: 'Asignado a $usuarioAsignado - $departamento',
    );

    notifyListeners();
  }

  /// Reload all data from the database.
  Future<void> reload() async {
    _setLoading(true);
    try {
      await _loadAssets();
      await _loadMovements();
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    if (value) _error = null;
    notifyListeners();
  }
}
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import '../models/asset.dart';
import '../models/movement.dart';

class DatabaseHelper {
  static const String _dbName = 'gestion_activos.db';
  static const int _dbVersion = 4;
  static const String _assetsTable = 'assets';
  static const String _movementsTable = 'movements';

  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_assetsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        serial TEXT NOT NULL UNIQUE,
        modelo TEXT NOT NULL,
        fechaRegistro TEXT NOT NULL,
        categoria TEXT NOT NULL DEFAULT 'Sin categoría',
        estado TEXT NOT NULL DEFAULT 'Registrado',
        movimiento TEXT NOT NULL DEFAULT 'Entrada',
        departamento TEXT NOT NULL DEFAULT '',
        usuarioAsignado TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE $_movementsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tipo_movimiento TEXT NOT NULL,
        serial TEXT NOT NULL,
        modelo TEXT NOT NULL,
        usuario_sistema TEXT NOT NULL,
        fecha_hora TEXT NOT NULL,
        ip_origen TEXT NOT NULL DEFAULT '',
        observaciones TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_movements_serial ON $_movementsTable(serial)
    ''');

    await db.execute('''
      CREATE INDEX idx_movements_fecha ON $_movementsTable(fecha_hora)
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE $_assetsTable ADD COLUMN movimiento TEXT NOT NULL DEFAULT \'Entrada\'',
      );
    }
    if (oldVersion < 3) {
      await db.execute(
        'ALTER TABLE $_assetsTable ADD COLUMN departamento TEXT NOT NULL DEFAULT \'\'',
      );
      await db.execute(
        'ALTER TABLE $_assetsTable ADD COLUMN usuarioAsignado TEXT NOT NULL DEFAULT \'\'',
      );
    }
    if (oldVersion < 4) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $_movementsTable (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          tipo_movimiento TEXT NOT NULL,
          serial TEXT NOT NULL,
          modelo TEXT NOT NULL,
          usuario_sistema TEXT NOT NULL,
          fecha_hora TEXT NOT NULL,
          ip_origen TEXT NOT NULL DEFAULT '',
          observaciones TEXT NOT NULL DEFAULT ''
        )
      ''');
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_movements_serial ON $_movementsTable(serial)',
      );
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_movements_fecha ON $_movementsTable(fecha_hora)',
      );
    }
  }

  // ========== Asset CRUD ==========

  Future<Asset> insertAsset(Asset asset) async {
    final db = await database;
    final map = asset.toMap()..remove('id');
    final id = await db.insert(_assetsTable, map);
    return asset.copyWith(id: id);
  }

  Future<List<Asset>> getAllAssets() async {
    final db = await database;
    final maps = await db.query(_assetsTable, orderBy: 'id DESC');
    return maps.map((m) => Asset.fromMap(m)).toList();
  }

  Future<Asset?> getAssetBySerial(String serial) async {
    final db = await database;
    final maps = await db.query(
      _assetsTable,
      where: 'serial = ?',
      whereArgs: [serial],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Asset.fromMap(maps.first);
  }

  Future<Asset?> getAssetById(int id) async {
    final db = await database;
    final maps = await db.query(
      _assetsTable,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Asset.fromMap(maps.first);
  }

  Future<int> updateAsset(Asset asset) async {
    final db = await database;
    return db.update(
      _assetsTable,
      asset.toMap(),
      where: 'id = ?',
      whereArgs: [asset.id],
    );
  }

  Future<int> deleteAsset(int id) async {
    final db = await database;
    return db.delete(_assetsTable, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteAssetBySerial(String serial) async {
    final db = await database;
    return db.delete(_assetsTable, where: 'serial = ?', whereArgs: [serial]);
  }

  Future<bool> assetExists(String serial) async {
    final db = await database;
    final count = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM $_assetsTable WHERE serial = ?',
        [serial],
      ),
    );
    return count != null && count > 0;
  }

  Future<int> getAssetCount() async {
    final db = await database;
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM $_assetsTable'),
    );
    return count ?? 0;
  }

  Future<int> getEntradasCount() async {
    final db = await database;
    final count = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM $_assetsTable WHERE movimiento = ?',
        ['Entrada'],
      ),
    );
    return count ?? 0;
  }

  Future<int> getSalidasCount() async {
    final db = await database;
    final count = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM $_assetsTable WHERE movimiento = ?',
        ['Salida'],
      ),
    );
    return count ?? 0;
  }

  Future<List<Asset>> searchAssets(String query) async {
    final db = await database;
    final likeQuery = '%$query%';
    final maps = await db.query(
      _assetsTable,
      where: 'serial LIKE ? OR modelo LIKE ? OR categoria LIKE ? OR departamento LIKE ? OR usuarioAsignado LIKE ?',
      whereArgs: [likeQuery, likeQuery, likeQuery, likeQuery, likeQuery],
      orderBy: 'id DESC',
    );
    return maps.map((m) => Asset.fromMap(m)).toList();
  }

  // ========== Movements CRUD ==========

  Future<Movement> insertMovement(Movement movement) async {
    final db = await database;
    final map = movement.toMap()..remove('id');
    final id = await db.insert(_movementsTable, map);
    return movement.copyWith(id: id);
  }

  Future<List<Movement>> getAllMovements() async {
    final db = await database;
    final maps = await db.query(_movementsTable, orderBy: 'id DESC');
    return maps.map((m) => Movement.fromMap(m)).toList();
  }

  Future<List<Movement>> getMovementsBySerial(String serial) async {
    final db = await database;
    final maps = await db.query(
      _movementsTable,
      where: 'serial = ?',
      whereArgs: [serial],
      orderBy: 'fecha_hora DESC',
    );
    return maps.map((m) => Movement.fromMap(m)).toList();
  }

  Future<List<Movement>> getMovementsByType(String tipo) async {
    final db = await database;
    final maps = await db.query(
      _movementsTable,
      where: 'tipo_movimiento = ?',
      whereArgs: [tipo],
      orderBy: 'fecha_hora DESC',
    );
    return maps.map((m) => Movement.fromMap(m)).toList();
  }

  Future<int> getMovementCount() async {
    final db = await database;
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM $_movementsTable'),
    );
    return count ?? 0;
  }
}
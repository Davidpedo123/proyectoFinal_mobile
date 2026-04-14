import 'package:gestion_activos_app/models/asset.dart';

/// Shared test fixtures for Asset creation.
/// These provide consistent, reusable test data across all test files.
class AssetFixtures {
  /// A standard laptop asset
  static Asset laptop() => Asset(
        serial: 'SN-LAPTOP-001',
        modelo: 'Dell Latitude 5520',
        fechaRegistro: DateTime(2024, 3, 15, 10, 0, 0),
        categoria: 'Laptop',
        estado: 'En uso',
      );

  /// A standard desktop asset
  static Asset desktop() => Asset(
        serial: 'SN-DESKTOP-001',
        modelo: 'HP ProDesk 400 G7',
        fechaRegistro: DateTime(2024, 5, 20, 14, 30, 0),
        categoria: 'Escritorio',
        estado: 'Registrado',
      );

  /// A scanned asset (estado = 'Escaneado')
  static Asset scannedAsset() => Asset(
        serial: 'SN-SCAN-001',
        modelo: 'Lenovo ThinkPad T14',
        fechaRegistro: DateTime(2024, 6, 1, 9, 0, 0),
        categoria: 'Laptop',
        estado: 'Escaneado',
      );

  /// An asset with minimal/default values
  static Asset minimalAsset() => Asset(
        serial: 'SN-MIN-001',
        modelo: 'Test Model',
        fechaRegistro: DateTime(2024, 1, 1),
      );

  /// An asset created from QR scan format SN:XXX|MOD:YYY
  static Asset fromQrFormat() => Asset(
        serial: 'QR-SN-002',
        modelo: 'Dell OptiPlex 7090',
        fechaRegistro: DateTime(2024, 7, 10, 11, 0, 0),
        estado: 'Escaneado',
      );

  /// Create multiple assets for list testing
  static List<Asset> multipleAssets(int count) => List.generate(
        count,
        (i) => Asset(
          serial: 'SN-BATCH-${i.toString().padLeft(3, '0')}',
          modelo: 'Model $i',
          fechaRegistro: DateTime(2024, 1, i + 1 > 28 ? 28 : i + 1),
          categoria: i % 2 == 0 ? 'Laptop' : 'Escritorio',
          estado: 'Registrado',
        ),
      );
}

/// Valid QR/scan format strings for scanner testing
class ScanFormatFixtures {
  /// Standard SN:XXX|MOD:YYY format
  static const standardFormat = 'SN:ABC-123|MOD:Dell OptiPlex 7090';

  /// Comma-separated format: serial,modelo
  static const commaFormat = 'ABC-123,Dell OptiPlex 7090';

  /// Single value (just serial, no model)
  static const serialOnlyFormat = 'ABC-123';

  /// QR format with special characters in model
  static const specialCharsFormat = 'SN:XYZ-789|MOD:HP ProBook 450 (i7)';

  /// Multiple pipe separators
  static const multiPipeFormat = 'SN:MULTI-001|MOD:Dell Latitude 5520|EXTRA:ignore';
}
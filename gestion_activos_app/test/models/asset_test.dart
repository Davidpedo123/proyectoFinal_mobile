import 'package:flutter_test/flutter_test.dart';
import 'package:gestion_activos_app/models/asset.dart';

void main() {
  group('Asset', () {
    test('crea Asset con valores por defecto', () {
      final asset = Asset(
        serial: 'SN-001',
        modelo: 'Dell OptiPlex',
        fechaRegistro: DateTime(2026, 1, 1),
      );

      expect(asset.serial, 'SN-001');
      expect(asset.modelo, 'Dell OptiPlex');
      expect(asset.categoria, 'Sin categoría');
      expect(asset.estado, 'Registrado');
    });

    test('crea Asset con valores personalizados', () {
      final asset = Asset(
        serial: 'SN-002',
        modelo: 'HP ProBook',
        fechaRegistro: DateTime(2026, 3, 15),
        categoria: 'Laptop',
        estado: 'Escaneado',
      );

      expect(asset.categoria, 'Laptop');
      expect(asset.estado, 'Escaneado');
    });

    test('igualdad basada en serial', () {
      final asset1 = Asset(
        serial: 'SN-001',
        modelo: 'Dell',
        fechaRegistro: DateTime(2026, 1, 1),
      );
      final asset2 = Asset(
        serial: 'SN-001',
        modelo: 'HP',
        fechaRegistro: DateTime(2026, 2, 1),
      );

      expect(asset1, equals(asset2));
      expect(asset1.hashCode, equals(asset2.hashCode));
    });

    test('seriales diferentes no son iguales', () {
      final asset1 = Asset(
        serial: 'SN-001',
        modelo: 'Dell',
        fechaRegistro: DateTime(2026, 1, 1),
      );
      final asset2 = Asset(
        serial: 'SN-002',
        modelo: 'Dell',
        fechaRegistro: DateTime(2026, 1, 1),
      );

      expect(asset1, isNot(equals(asset2)));
    });

    test('toJson serializa correctamente', () {
      final date = DateTime(2026, 4, 10);
      final asset = Asset(
        serial: 'SN-001',
        modelo: 'Dell OptiPlex',
        fechaRegistro: date,
        categoria: 'Desktop',
        estado: 'Registrado',
      );

      final json = asset.toJson();

      expect(json['serial'], 'SN-001');
      expect(json['modelo'], 'Dell OptiPlex');
      expect(json['fechaRegistro'], date.toIso8601String());
      expect(json['categoria'], 'Desktop');
      expect(json['estado'], 'Registrado');
    });

    test('fromJson deserializa correctamente', () {
      final json = {
        'serial': 'SN-001',
        'modelo': 'Dell OptiPlex',
        'fechaRegistro': '2026-04-10T10:30:00.000',
        'categoria': 'Desktop',
        'estado': 'Escaneado',
      };

      final asset = Asset.fromJson(json);

      expect(asset.serial, 'SN-001');
      expect(asset.modelo, 'Dell OptiPlex');
      expect(asset.categoria, 'Desktop');
      expect(asset.estado, 'Escaneado');
    });

    test('fromJson usa valores por defecto si faltan campos', () {
      final json = {
        'serial': 'SN-001',
        'modelo': 'Dell',
        'fechaRegistro': '2026-04-10T10:30:00.000',
      };

      final asset = Asset.fromJson(json);

      expect(asset.categoria, 'Sin categoría');
      expect(asset.estado, 'Registrado');
    });

    test('toJson/fromJson round-trip', () {
      final asset = Asset(
        serial: 'SN-003',
        modelo: 'Lenovo ThinkPad',
        fechaRegistro: DateTime(2026, 4, 10),
        categoria: 'Laptop',
        estado: 'Escaneado',
      );

      final json = asset.toJson();
      final restored = Asset.fromJson(json);

      expect(restored.serial, asset.serial);
      expect(restored.modelo, asset.modelo);
      expect(restored.categoria, asset.categoria);
      expect(restored.estado, asset.estado);
    });
  });
}
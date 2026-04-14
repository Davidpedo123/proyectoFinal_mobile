import 'package:flutter_test/flutter_test.dart';
import 'package:gestion_activos_app/models/asset.dart';
import 'package:gestion_activos_app/services/asset_provider.dart';

void main() {
  group('AssetProvider', () {
    late AssetProvider provider;

    setUp(() {
      provider = AssetProvider();
    });

    test('inicia sin activos', () {
      expect(provider.assets, isEmpty);
    });

    test('addAsset agrega un activo', () {
      final asset = Asset(
        serial: 'SN-001',
        modelo: 'Dell',
        fechaRegistro: DateTime(2026, 1, 1),
      );

      provider.addAsset(asset);

      expect(provider.assets.length, 1);
      expect(provider.assets.first.serial, 'SN-001');
    });

    test('addAsset no agrega duplicados por serial', () {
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

      provider.addAsset(asset1);
      provider.addAsset(asset2);

      expect(provider.assets.length, 1);
      expect(provider.assets.first.modelo, 'Dell');
    });

    test('addAsset inserta al inicio', () {
      final asset1 = Asset(
        serial: 'SN-001',
        modelo: 'Dell',
        fechaRegistro: DateTime(2026, 1, 1),
      );
      final asset2 = Asset(
        serial: 'SN-002',
        modelo: 'HP',
        fechaRegistro: DateTime(2026, 1, 2),
      );

      provider.addAsset(asset1);
      provider.addAsset(asset2);

      expect(provider.assets.first.serial, 'SN-002');
      expect(provider.assets.last.serial, 'SN-001');
    });

    test('removeAsset elimina por serial', () {
      final asset = Asset(
        serial: 'SN-001',
        modelo: 'Dell',
        fechaRegistro: DateTime(2026, 1, 1),
      );

      provider.addAsset(asset);
      expect(provider.assets.length, 1);

      provider.removeAsset('SN-001');
      expect(provider.assets, isEmpty);
    });

    test('removeAsset no falla si serial no existe', () {
      provider.removeAsset('SN-999');
      expect(provider.assets, isEmpty);
    });

    test('updateAsset actualiza un activo existente', () {
      final asset = Asset(
        serial: 'SN-001',
        modelo: 'Dell',
        fechaRegistro: DateTime(2026, 1, 1),
        categoria: 'Desktop',
        estado: 'Registrado',
      );

      provider.addAsset(asset);

      final updated = Asset(
        serial: 'SN-001',
        modelo: 'Dell OptiPlex 7090',
        fechaRegistro: DateTime(2026, 1, 1),
        categoria: 'Laptop',
        estado: 'Escaneado',
      );

      provider.updateAsset(updated);

      expect(provider.assets.first.modelo, 'Dell OptiPlex 7090');
      expect(provider.assets.first.categoria, 'Laptop');
      expect(provider.assets.first.estado, 'Escaneado');
    });

    test('updateAsset no hace nada si serial no existe', () {
      final asset = Asset(
        serial: 'SN-001',
        modelo: 'Dell',
        fechaRegistro: DateTime(2026, 1, 1),
      );

      provider.addAsset(asset);

      final updated = Asset(
        serial: 'SN-999',
        modelo: 'HP',
        fechaRegistro: DateTime(2026, 1, 1),
      );

      provider.updateAsset(updated);

      expect(provider.assets.length, 1);
      expect(provider.assets.first.serial, 'SN-001');
    });

    test('notifyListeners se llama al agregar', () {
      int callCount = 0;
      provider.addListener(() => callCount++);

      final asset = Asset(
        serial: 'SN-001',
        modelo: 'Dell',
        fechaRegistro: DateTime(2026, 1, 1),
      );

      provider.addAsset(asset);
      expect(callCount, 1);
    });

    test('notifyListeners se llama al eliminar', () {
      final asset = Asset(
        serial: 'SN-001',
        modelo: 'Dell',
        fechaRegistro: DateTime(2026, 1, 1),
      );

      provider.addAsset(asset);

      int callCount = 0;
      provider.addListener(() => callCount++);

      provider.removeAsset('SN-001');
      expect(callCount, 1);
    });

    test('notifyListeners se llama al actualizar', () {
      final asset = Asset(
        serial: 'SN-001',
        modelo: 'Dell',
        fechaRegistro: DateTime(2026, 1, 1),
      );

      provider.addAsset(asset);

      int callCount = 0;
      provider.addListener(() => callCount++);

      final updated = Asset(
        serial: 'SN-001',
        modelo: 'HP',
        fechaRegistro: DateTime(2026, 1, 1),
      );

      provider.updateAsset(updated);
      expect(callCount, 1);
    });

    test('addAsset duplicado no llama notifyListeners', () {
      final asset = Asset(
        serial: 'SN-001',
        modelo: 'Dell',
        fechaRegistro: DateTime(2026, 1, 1),
      );

      provider.addAsset(asset);

      int callCount = 0;
      provider.addListener(() => callCount++);

      provider.addAsset(asset);
      expect(callCount, 0);
    });

    test('assets retorna lista inmodificable', () {
      final asset = Asset(
        serial: 'SN-001',
        modelo: 'Dell',
        fechaRegistro: DateTime(2026, 1, 1),
      );

      provider.addAsset(asset);

      expect(() => provider.assets.clear(), throwsA(isA<UnsupportedError>()));
    });
  });
}
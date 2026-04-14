import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:gestion_activos_app/models/asset.dart';
import 'package:gestion_activos_app/screens/generator_screen.dart';
import 'package:gestion_activos_app/services/asset_provider.dart';

void main() {
  group('GeneratorScreen', () {
    Widget createTestApp({String? initialSerial, String? initialModel}) {
      return MaterialApp(
        home: ChangeNotifierProvider(
          create: (_) => AssetProvider(),
          child: GeneratorScreen(
            // TODO: Una vez implementado, GeneratorScreen debe aceptar
            // initialSerial e initialModel como parámetros opcionales
            // initialSerial: initialSerial,
            // initialModel: initialModel,
          ),
        ),
      );
    }

    testWidgets('muestra campos de serial y modelo', (WidgetTester tester) async {
      await tester.pumpWidget(createTestApp());

      expect(find.text('Serial Number (SN) *'), findsOneWidget);
      expect(find.text('Modelo'), findsOneWidget);
    });

    testWidgets('muestra selector de formato', (WidgetTester tester) async {
      await tester.pumpWidget(createTestApp());

      expect(find.text('QR'), findsOneWidget);
      expect(find.text('Barras'), findsOneWidget);
      expect(find.text('Ambos'), findsOneWidget);
    });

    testWidgets('muestra error si serial está vacío al generar', (WidgetTester tester) async {
      await tester.pumpWidget(createTestApp());

      await tester.tap(find.text('Generar Código'));
      await tester.pumpAndSettle();

      expect(find.text('Ingresa el Serial Number'), findsOneWidget);
    });

    testWidgets('placeholder: pre-llenar datos desde escáner (BUG-003)',
        (WidgetTester tester) async {
      // TODO: Una vez implementado el fix, testear que:
      // 1. GeneratorScreen acepta initialSerial e initialModel
      // 2. Los campos se pre-llenan con estos valores
      // 3. El usuario puede modificar los valores antes de generar
    }, skip: true);

    testWidgets('placeholder: exportar código de barras además de QR (BUG-004)',
        (WidgetTester tester) async {
      // TODO: Una vez implementado el fix, testear que:
      // 1. Se puede compartir el código de barras como imagen PNG
      // 2. Se puede compartir QR + barras juntos
      // 3. El botón de compartir cambia según el formato seleccionado
    }, skip: true);

    testWidgets('genera QR correctamente', (WidgetTester tester) async {
      await tester.pumpWidget(createTestApp());

      // Ingresar serial
      await tester.enterText(
        find.widgetWithText(TextField, 'Serial Number (SN) *').first,
        'SN-001',
      );
      await tester.pump();

      // Seleccionar QR
      await tester.tap(find.text('QR'));
      await tester.pumpAndSettle();

      // Generar
      await tester.tap(find.text('Generar Código'));
      await tester.pumpAndSettle();

      // Verificar que se generó
      expect(find.text('Códigos generados'), findsOneWidget);
    });

    testWidgets('genera código de barras correctamente', (WidgetTester tester) async {
      await tester.pumpWidget(createTestApp());

      // Ingresar serial
      await tester.enterText(
        find.widgetWithText(TextField, 'Serial Number (SN) *').first,
        'SN-002',
      );
      await tester.pump();

      // Seleccionar Barras
      await tester.tap(find.text('Barras'));
      await tester.pumpAndSettle();

      // Generar
      await tester.tap(find.text('Generar Código'));
      await tester.pumpAndSettle();

      // Verificar que se generó
      expect(find.text('Códigos generados'), findsOneWidget);
    });
  });
}
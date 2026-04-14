import 'package:flutter_test/flutter_test.dart';
import 'package:gestion_activos_app/main.dart';

void main() {
  testWidgets('App renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const GestionActivosApp());
    await tester.pumpAndSettle();

    expect(find.text('Gestión de Activos TI'), findsOneWidget);
    expect(find.text('Escanear'), findsOneWidget);
    expect(find.text('Generar'), findsOneWidget);
  });
}
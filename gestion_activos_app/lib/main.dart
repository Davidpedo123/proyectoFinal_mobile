import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/asset_provider.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GestionActivosApp());
}

class GestionActivosApp extends StatelessWidget {
  const GestionActivosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AssetProvider()..init(),
      child: MaterialApp(
        title: 'Gestión Activos TI',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
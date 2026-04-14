import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/asset.dart';
import '../services/asset_provider.dart';
import 'scanner_screen.dart';
import 'generator_screen.dart';
import 'asset_detail_screen.dart';
import 'movements_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          _DashboardTab(),
          _AssetListTab(),
          MovementsScreen(),
          _ProfileTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Inicio'),
          NavigationDestination(icon: Icon(Icons.inventory_2), label: 'Activos'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Movimientos'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}

// ==================== Dashboard Tab ====================

class _DashboardTab extends StatelessWidget {
  const _DashboardTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AssetProvider>();
    final total = provider.totalAssets;
    final entradas = provider.entradasCount;
    final salidas = provider.salidasCount;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with user greeting
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gestión de Activos TI',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Hola, ${provider.currentUser.nombre}',
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: Icon(
                    Icons.person,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Stats cards
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: _StatItem(
                        icon: Icons.devices,
                        label: 'Total',
                        value: '$total',
                        color: Colors.blue,
                      ),
                    ),
                    Expanded(
                      child: _StatItem(
                        icon: Icons.login,
                        label: 'Entradas',
                        value: '$entradas',
                        color: Colors.green,
                      ),
                    ),
                    Expanded(
                      child: _StatItem(
                        icon: Icons.logout,
                        label: 'Salidas',
                        value: '$salidas',
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Quick actions
            Text(
              'Acciones rápidas',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _ActionCard(
                    icon: Icons.qr_code_scanner,
                    title: 'Escanear',
                    subtitle: 'Leer código de barras o QR',
                    color: Colors.indigo,
                    onTap: () => _navigateToScanner(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ActionCard(
                    icon: Icons.qr_code_2,
                    title: 'Generar',
                    subtitle: 'Crear QR o código de barras',
                    color: Colors.teal,
                    onTap: () => _navigateToGenerator(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Recent assets
            if (provider.assets.isNotEmpty) ...[
              Text(
                'Registros recientes',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ...provider.assets.take(5).map((asset) => _AssetTile(asset: asset)),
            ],
          ],
        ),
      ),
    );
  }

  void _navigateToScanner(BuildContext context) async {
    final result = await Navigator.push<Asset?>(
      context,
      MaterialPageRoute(builder: (_) => const ScannerScreen()),
    );
    if (result != null && context.mounted) {
      context.read<AssetProvider>().addAsset(result);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Activo ${result.serial} registrado (${result.movimiento})'),
          backgroundColor: result.movimiento == 'Entrada' ? Colors.green : Colors.red,
        ),
      );
    }
  }

  void _navigateToGenerator(BuildContext context) async {
    final result = await Navigator.push<Asset?>(
      context,
      MaterialPageRoute(builder: (_) => const GeneratorScreen()),
    );
    if (result != null && context.mounted) {
      context.read<AssetProvider>().addAsset(result);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Activo ${result.serial} registrado (${result.movimiento})'),
          backgroundColor: result.movimiento == 'Entrada' ? Colors.green : Colors.red,
        ),
      );
    }
  }
}

// ==================== Asset List Tab ====================

class _AssetListTab extends StatefulWidget {
  const _AssetListTab();

  @override
  State<_AssetListTab> createState() => _AssetListTabState();
}

class _AssetListTabState extends State<_AssetListTab> {
  String _searchQuery = '';
  final _searchController = TextEditingController();
  String _filterMovimiento = 'Todos';
  String _filterCategoria = 'Todas';

  static const List<String> _movimientoOptions = ['Todos', 'Entrada', 'Salida'];
  static const List<String> _categoriaOptions = [
    'Todas',
    'Sin categoría',
    'Impresora',
    'Escáner',
    'PC',
    'Monitor',
    'Laptop',
    'Móvil',
    'Teléfono',
    'Otro',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Asset> _applyFilters(List<Asset> assets) {
    var filtered = assets;

    if (_filterMovimiento != 'Todos') {
      filtered = filtered.where((a) => a.movimiento == _filterMovimiento).toList();
    }
    if (_filterCategoria != 'Todas') {
      filtered = filtered.where((a) => a.categoria == _filterCategoria).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      filtered = filtered.where((a) {
        return a.serial.toLowerCase().contains(q) ||
            a.modelo.toLowerCase().contains(q) ||
            a.departamento.toLowerCase().contains(q) ||
            a.usuarioAsignado.toLowerCase().contains(q);
      }).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AssetProvider>();
    final assets = _applyFilters(provider.assets);

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Row(
              children: [
                const Text(
                  'Activos registrados',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton.filled(
                  icon: const Icon(Icons.add),
                  onPressed: () async {
                    final result = await Navigator.push<Asset?>(
                      context,
                      MaterialPageRoute(builder: (_) => const GeneratorScreen()),
                    );
                    if (result != null && context.mounted) {
                      context.read<AssetProvider>().addAsset(result);
                    }
                  },
                ),
              ],
            ),
          ),
          // Search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: SearchBar(
              controller: _searchController,
              hintText: 'Buscar por serial, modelo, depto...',
              leading: const Icon(Icons.search),
              trailing: _searchQuery.isNotEmpty
                  ? [
                      IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      ),
                    ]
                  : null,
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),
          const SizedBox(height: 4),
          // Filter chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _movimientoOptions.length + _categoriaOptions.length - 1,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (context, index) {
                  if (index < _movimientoOptions.length) {
                    final option = _movimientoOptions[index];
                    final isSelected = _filterMovimiento == option;
                    return FilterChip(
                      selected: isSelected,
                      label: Text(option),
                      onSelected: (selected) {
                        if (selected) setState(() => _filterMovimiento = option);
                      },
                    );
                  }
                  final catIndex = index - _movimientoOptions.length + 1;
                  final option = _categoriaOptions[catIndex];
                  final isSelected = _filterCategoria == option;
                  return FilterChip(
                    selected: isSelected,
                    label: Text(option),
                    onSelected: (selected) {
                      if (selected) setState(() => _filterCategoria = option);
                    },
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Assets list
          if (assets.isEmpty)
            const Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text('No hay activos registrados'),
                    Text('Escanea o genera un código para empezar'),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: assets.length,
                itemBuilder: (context, index) {
                  final asset = assets[index];
                  return _AssetTile(
                    asset: asset,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => AssetDetailScreen(asset: asset)),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

// ==================== Profile Tab ====================

class _ProfileTab extends StatefulWidget {
  const _ProfileTab();

  @override
  State<_ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<_ProfileTab> {
  final _usernameCtrl = TextEditingController();
  final _nombreCtrl = TextEditingController();
  String _selectedRol = 'Tecnico';

  @override
  void initState() {
    super.initState();
    final user = context.read<AssetProvider>().currentUser;
    _usernameCtrl.text = user.username;
    _nombreCtrl.text = user.nombre;
    _selectedRol = user.rol;
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _nombreCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AssetProvider>();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Center(
              child: CircleAvatar(
                radius: 48,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Icon(
                  Icons.person,
                  size: 48,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                provider.currentUser.nombre,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 6),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: provider.currentUser.esAdministrador
                      ? Colors.purple.withValues(alpha: 0.12)
                      : Colors.indigo.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  provider.currentUser.rol,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: provider.currentUser.esAdministrador
                        ? Colors.purple[800]
                        : Colors.indigo[800],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Configuración de sesión',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _usernameCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre de usuario',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.badge),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nombreCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre completo',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedRol,
              decoration: const InputDecoration(
                labelText: 'Rol',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.admin_panel_settings),
              ),
              items: const [
                DropdownMenuItem(value: 'Tecnico', child: Text('Técnico')),
                DropdownMenuItem(value: 'Administrador', child: Text('Administrador')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _selectedRol = v);
              },
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _saveProfile,
              icon: const Icon(Icons.save),
              label: const Text('Guardar sesión'),
            ),
            const SizedBox(height: 32),
            // Stats summary
            Text(
              'Resumen del sistema',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _ProfileStatRow(
                      icon: Icons.devices,
                      label: 'Activos registrados',
                      value: '${provider.totalAssets}',
                    ),
                    const Divider(height: 16),
                    _ProfileStatRow(
                      icon: Icons.history,
                      label: 'Movimientos registrados',
                      value: '${provider.movements.length}',
                    ),
                    const Divider(height: 16),
                    _ProfileStatRow(
                      icon: Icons.login,
                      label: 'Entradas',
                      value: '${provider.entradasCount}',
                    ),
                    const Divider(height: 16),
                    _ProfileStatRow(
                      icon: Icons.logout,
                      label: 'Salidas',
                      value: '${provider.salidasCount}',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveProfile() {
    final username = _usernameCtrl.text.trim();
    final nombre = _nombreCtrl.text.trim();
    if (username.isEmpty || nombre.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa todos los campos')),
      );
      return;
    }
    context.read<AssetProvider>().setSessionUser(username, nombre, _selectedRol);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sesión actualizada')),
    );
  }
}

class _ProfileStatRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileStatRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Expanded(child: Text(label)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }
}

// ==================== Shared Widgets ====================

class _AssetTile extends StatelessWidget {
  final Asset asset;
  final VoidCallback? onTap;

  const _AssetTile({required this.asset, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: asset.movimiento == 'Entrada'
              ? Colors.green.withValues(alpha: 0.15)
              : Colors.red.withValues(alpha: 0.15),
          child: Icon(
            asset.movimiento == 'Entrada' ? Icons.login : Icons.logout,
            color: asset.movimiento == 'Entrada' ? Colors.green : Colors.red,
            size: 20,
          ),
        ),
        title: Text(
          asset.serial,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${asset.modelo}${asset.departamento.isNotEmpty ? ' • ${asset.departamento}' : ''}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: asset.movimiento == 'Entrada'
                ? Colors.green.withValues(alpha: 0.12)
                : Colors.red.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            asset.movimiento,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: asset.movimiento == 'Entrada' ? Colors.green[800] : Colors.red[800],
            ),
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 32, color: color),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 32, color: color),
              ),
              const SizedBox(height: 12),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
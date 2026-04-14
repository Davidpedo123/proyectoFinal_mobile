import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../models/asset.dart';
import '../services/asset_provider.dart';
import 'asset_detail_screen.dart';
import 'generator_screen.dart';

/// Predefined asset categories for classification.
const List<String> kCategorias = [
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

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
  );
  bool _scanned = false;
  String? _lastCode;
  String? _pendingSerial; // Set when waiting to scan model separately

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_scanned) return;

    final barcode = capture.barcodes.firstOrNull;
    if (barcode == null || barcode.rawValue == null) return;

    final code = barcode.rawValue!;
    if (code == _lastCode) return;

    _lastCode = code;
    _scanned = true;
    _controller.stop();

    // If we're waiting for the model scan, combine with pending serial
    if (_pendingSerial != null) {
      final modelValue = code.trim();
      _pendingSerial = null; // Clear before showing sheet
      _showNewAssetSheet(
        initialSerial: _extractSerial(_lastCode!),
        initialModelo: modelValue,
        rawValue: code,
        format: barcode.format.name,
      );
      return;
    }

    // Parse the scanned value
    final parsed = _parseScannedValue(code);
    final serial = parsed['serial']!;
    final modelo = parsed['modelo']!;

    // Look up asset by serial number
    _lookupAsset(serial, modelo, code, barcode.format.name);
  }

  /// Extract just the serial from a raw scanned value (for model-scan flow).
  String _extractSerial(String raw) {
    final parsed = _parseScannedValue(raw);
    return parsed['serial'] ?? raw.trim();
  }

  Future<void> _lookupAsset(String serial, String modelo, String rawValue, String format) async {
    final provider = context.read<AssetProvider>();
    final existingAsset = await provider.findBySerial(serial);

    if (!mounted) return;

    if (existingAsset != null) {
      // Asset found — show details
      _showAssetFoundSheet(existingAsset, rawValue, format);
    } else {
      // No asset found — offer to register
      _showNewAssetSheet(
        initialSerial: serial,
        initialModelo: modelo,
        rawValue: rawValue,
        format: format,
      );
    }
  }

  void _showAssetFoundSheet(Asset asset, String rawValue, String format) {
    // Auto-copy serial to clipboard (Issue 1)
    Clipboard.setData(ClipboardData(text: asset.serial));
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      builder: (sheetContext) => _AssetFoundSheet(
        asset: asset,
        rawValue: rawValue,
        format: format,
        onViewDetails: () {
          Navigator.pop(sheetContext); // close bottom sheet
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AssetDetailScreen(asset: asset)),
          ).then((_) {
            // After viewing details, close scanner and go home
            Navigator.pop(context); // close ScannerScreen
          });
        },
        onRescan: () {
          Navigator.pop(sheetContext);
          _resetScanner();
        },
        onGenerateCode: () {
          final serial = asset.serial;
          final modelo = asset.modelo;
          Navigator.pop(sheetContext); // close bottom sheet
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => GeneratorScreen(
                initialSerial: serial,
                initialModelo: modelo,
              ),
            ),
          ).then((result) {
            if (result is Asset) {
              // Return the generated asset to home screen
              Navigator.pop(context, result);
            } else {
              _resetScanner();
            }
          });
        },
        onToggleMovimiento: () async {
          final provider = context.read<AssetProvider>();
          final newMovimiento = asset.movimiento == 'Entrada' ? 'Salida' : 'Entrada';
          final updatedAsset = asset.copyWith(movimiento: newMovimiento);
          await provider.updateAsset(updatedAsset);
          if (context.mounted) {
            Navigator.pop(sheetContext); // close bottom sheet
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Movimiento cambiado a $newMovimiento para ${asset.serial}'),
                backgroundColor: newMovimiento == 'Entrada' ? Colors.green : Colors.red,
              ),
            );
            _resetScanner();
          }
        },
      ),
    );
  }

  void _showNewAssetSheet({
    required String initialSerial,
    required String initialModelo,
    required String rawValue,
    required String format,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      builder: (sheetContext) => _NewAssetSheet(
        initialSerial: initialSerial,
        initialModelo: initialModelo,
        rawValue: rawValue,
        format: format,
        onConfirm: (serial, modelo, movimiento, categoria) {
          final asset = Asset(
            serial: serial,
            modelo: modelo.isNotEmpty ? modelo : 'N/A',
            fechaRegistro: DateTime.now(),
            estado: 'Escaneado',
            movimiento: movimiento,
            categoria: categoria,
          );
          Navigator.pop(sheetContext); // close bottom sheet
          Navigator.pop(context, asset); // close ScannerScreen, return asset
        },
        onScanModel: (currentSerial) {
          Navigator.pop(sheetContext); // close bottom sheet
          setState(() {
            _scanned = false;
            _lastCode = null;
            _pendingSerial = currentSerial;
          });
          _controller.start();
        },
        onGenerateCode: (serial, modelo) {
          Navigator.pop(sheetContext); // close bottom sheet
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => GeneratorScreen(
                initialSerial: serial,
                initialModelo: modelo.isNotEmpty ? modelo : 'N/A',
              ),
            ),
          ).then((result) {
            if (result is Asset) {
              Navigator.pop(context, result); // close ScannerScreen, return asset
            } else {
              _resetScanner();
            }
          });
        },
        onRescan: () {
          Navigator.pop(sheetContext);
          _resetScanner();
        },
      ),
    );
  }

  void _resetScanner() {
    setState(() {
      _scanned = false;
      _lastCode = null;
      _pendingSerial = null;
    });
    _controller.start();
  }

  /// Parse various QR/barcode formats to extract serial and model.
  Map<String, String> _parseScannedValue(String raw) {
    final trimmed = raw.trim();

    // Format: SN:XXX|MOD:YYY or SN:XXX;MOD:YYY
    if (trimmed.contains('SN:') && trimmed.contains('MOD:')) {
      String serial = trimmed;
      String modelo = '';
      // Split by | or ;
      for (final part in trimmed.split(RegExp(r'[|;]'))) {
        final p = part.trim();
        if (p.startsWith('SN:')) serial = p.substring(3).trim();
        if (p.startsWith('MOD:')) modelo = p.substring(4).trim();
      }
      return {'serial': serial, 'modelo': modelo};
    }

    // Format: {"sn":"XXX","model":"YYY"} (JSON)
    if (trimmed.startsWith('{')) {
      try {
        // Simple JSON parse without dart:convert for basic cases
        final snMatch = RegExp(r'"sn"\s*:\s*"([^"]+)"').firstMatch(trimmed);
        final modelMatch = RegExp(r'"model(?:o)?"\s*:\s*"([^"]+)"').firstMatch(trimmed);
        if (snMatch != null) {
          return {
            'serial': snMatch.group(1)?.trim() ?? trimmed,
            'modelo': modelMatch?.group(1)?.trim() ?? '',
          };
        }
      } catch (_) {
        // Ignore parse errors, fall through
      }
    }

    // Format: Serial:XXX Model:YYY or Serial XXX Model YYY
    final serialModelPattern = RegExp(
      r'[Ss]erial[:\s]+(\S+).*?[Mm]odel(?:o)?[:\s]+(.+)',
    );
    final smMatch = serialModelPattern.firstMatch(trimmed);
    if (smMatch != null) {
      return {
        'serial': smMatch.group(1)?.trim() ?? trimmed,
        'modelo': smMatch.group(2)?.trim() ?? '',
      };
    }

    // Format: XXX,YYY (comma-separated: serial,model)
    if (trimmed.contains(',')) {
      final parts = trimmed.split(',');
      return {
        'serial': parts[0].trim(),
        'modelo': parts.sublist(1).join(',').trim(),
      };
    }

    // Format: XXX\nYYY (newline-separated)
    if (trimmed.contains('\n')) {
      final lines = trimmed.split('\n').where((l) => l.trim().isNotEmpty).toList();
      if (lines.length >= 2) {
        return {'serial': lines[0].trim(), 'modelo': lines[1].trim()};
      }
    }

    // Single value -> treat entire content as serial
    return {'serial': trimmed, 'modelo': ''};
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_pendingSerial != null
            ? 'Escanear Modelo'
            : 'Escanear Código'),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on),
            tooltip: 'Flash',
            onPressed: () => _controller.toggleTorch(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          // Scan overlay
          Center(
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 2),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          // Instructions
          Positioned(
            left: 0,
            right: 0,
            bottom: 80,
            child: Container(
              padding: const EdgeInsets.all(16),
              color: Colors.black54,
              child: Text(
                _pendingSerial != null
                    ? 'Apunta al código del MODELO del equipo'
                    : 'Apunta la cámara al código de barras o QR del equipo',
                style: const TextStyle(color: Colors.white, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet shown when an existing asset is found by its serial number.
class _AssetFoundSheet extends StatelessWidget {
  final Asset asset;
  final String rawValue;
  final String format;
  final VoidCallback onViewDetails;
  final VoidCallback onRescan;
  final VoidCallback onGenerateCode;
  final VoidCallback onToggleMovimiento;

  const _AssetFoundSheet({
    required this.asset,
    required this.rawValue,
    required this.format,
    required this.onViewDetails,
    required this.onRescan,
    required this.onGenerateCode,
    required this.onToggleMovimiento,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.85,
      expand: false,
      builder: (context, scrollController) {
        return SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 28),
                  const SizedBox(width: 8),
                  Text(
                    'Activo encontrado',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Formato: $format',
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
              const SizedBox(height: 16),
              // Asset info card
              Card(
                color: Colors.green.withValues(alpha: 0.1),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.indigo.withValues(alpha: 0.1),
                            child: const Icon(Icons.devices, color: Colors.indigo),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  asset.serial,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  asset.modelo,
                                  style: TextStyle(color: Colors.grey[700]),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      _InfoRow(label: 'Modelo', value: asset.modelo),
                      _InfoRow(label: 'Categoría', value: asset.categoria),
                      _InfoRow(label: 'Estado', value: asset.estado),
                      _InfoRow(label: 'Movimiento', value: asset.movimiento),
                      _InfoRow(
                        label: 'Fecha registro',
                        value: '${asset.fechaRegistro.day}/${asset.fechaRegistro.month}/${asset.fechaRegistro.year}',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Action buttons
              FilledButton.icon(
                onPressed: onViewDetails,
                icon: const Icon(Icons.visibility),
                label: const Text('Ver Detalles del Activo'),
              ),
              const SizedBox(height: 8),
              // Toggle movimiento button
              if (asset.movimiento == 'Entrada')
                OutlinedButton.icon(
                  onPressed: onToggleMovimiento,
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: const Text('Registrar Salida', style: TextStyle(color: Colors.red)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    minimumSize: const Size(double.infinity, 48),
                  ),
                )
              else
                FilledButton.icon(
                  onPressed: onToggleMovimiento,
                  icon: const Icon(Icons.login),
                  label: const Text('Registrar Entrada'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.green,
                    minimumSize: const Size(double.infinity, 48),
                  ),
                ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onGenerateCode,
                      icon: const Icon(Icons.qr_code_2),
                      label: const Text('Generar Código'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onRescan,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Re-escanear'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}

/// Bottom sheet shown when no existing asset is found for the scanned serial.
class _NewAssetSheet extends StatefulWidget {
  final String initialSerial;
  final String initialModelo;
  final String rawValue;
  final String format;
  final void Function(String serial, String modelo, String movimiento, String categoria) onConfirm;
  final void Function(String currentSerial) onScanModel;
  final void Function(String serial, String modelo) onGenerateCode;
  final VoidCallback onRescan;

  const _NewAssetSheet({
    required this.initialSerial,
    required this.initialModelo,
    required this.rawValue,
    required this.format,
    required this.onConfirm,
    required this.onScanModel,
    required this.onGenerateCode,
    required this.onRescan,
  });

  @override
  State<_NewAssetSheet> createState() => _NewAssetSheetState();
}

class _NewAssetSheetState extends State<_NewAssetSheet> {
  late TextEditingController _serialCtrl;
  late TextEditingController _modeloCtrl;
  String _movimiento = 'Entrada'; // Default to Entrada
  String _categoria = 'Sin categoría';

  @override
  void initState() {
    super.initState();
    _serialCtrl = TextEditingController(text: widget.initialSerial);
    _modeloCtrl = TextEditingController(text: widget.initialModelo);
    // Auto-copy serial to clipboard (Issue 1)
    if (widget.initialSerial.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: widget.initialSerial));
    }
  }

  @override
  void dispose() {
    _serialCtrl.dispose();
    _modeloCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.8,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.add_circle, color: Colors.indigo, size: 28),
                  const SizedBox(width: 8),
                  Text(
                    'Registrar nuevo activo',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Formato: ${widget.format}',
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
              const SizedBox(height: 16),
              // Raw value display
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Código escaneado:',
                      style: TextStyle(color: Colors.grey[600], fontSize: 11),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.rawValue,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Serial field
              TextField(
                controller: _serialCtrl,
                decoration: const InputDecoration(
                  labelText: 'Serial Number (SN) *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.tag),
                  hintText: 'Ej: SN-001-2024',
                ),
                textCapitalization: TextCapitalization.characters,
              ),
              const SizedBox(height: 12),
              // Model field with scan button
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _modeloCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Modelo',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.devices),
                        hintText: 'Ej: Dell OptiPlex 7090',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 56,
                    child: OutlinedButton.icon(
                      onPressed: () => widget.onScanModel(_serialCtrl.text.trim()),
                      icon: const Icon(Icons.camera_alt, size: 18),
                      label: const Text('Escanear'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Movimiento (Entrada/Salida) dropdown
              DropdownButtonFormField<String>(
                initialValue: _movimiento,
                decoration: const InputDecoration(
                  labelText: 'Tipo de movimiento',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.swap_horiz),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Entrada',
                    child: Row(
                      children: [
                        Icon(Icons.login, color: Colors.green, size: 18),
                        SizedBox(width: 8),
                        Text('Entrada'),
                      ],
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Salida',
                    child: Row(
                      children: [
                        Icon(Icons.logout, color: Colors.red, size: 18),
                        SizedBox(width: 8),
                        Text('Salida'),
                      ],
                    ),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _movimiento = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              // Categoría dropdown
              DropdownButtonFormField<String>(
                initialValue: _categoria,
                decoration: const InputDecoration(
                  labelText: 'Categoría',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: kCategorias.map((cat) => DropdownMenuItem(
                  value: cat,
                  child: Text(cat),
                )).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _categoria = value);
                  }
                },
              ),
              const SizedBox(height: 24),
              // Action buttons
              FilledButton.icon(
                onPressed: () {
                  final serial = _serialCtrl.text.trim();
                  final modelo = _modeloCtrl.text.trim();
                  if (serial.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('El serial es requerido')),
                    );
                    return;
                  }
                  widget.onConfirm(serial, modelo, _movimiento, _categoria);
                },
                icon: const Icon(Icons.check),
                label: const Text('Registrar Activo'),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        final serial = _serialCtrl.text.trim();
                        final modelo = _modeloCtrl.text.trim();
                        widget.onGenerateCode(serial, modelo.isNotEmpty ? modelo : 'N/A');
                      },
                      icon: const Icon(Icons.qr_code_2),
                      label: const Text('Generar Código'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: widget.onRescan,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Re-escanear'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
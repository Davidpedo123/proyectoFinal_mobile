import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:barcode/barcode.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/asset.dart';

class GeneratorScreen extends StatefulWidget {
  final String? initialSerial;
  final String? initialModelo;

  const GeneratorScreen({
    super.key,
    this.initialSerial,
    this.initialModelo,
  });

  @override
  State<GeneratorScreen> createState() => _GeneratorScreenState();
}

class _GeneratorScreenState extends State<GeneratorScreen> {
  late TextEditingController _serialCtrl;
  late TextEditingController _modeloCtrl;
  final _serialFocus = FocusNode();
  final _modeloFocus = FocusNode();

  String _selectedFormat = 'both'; // 'qr', 'barcode', 'both'
  String _movimiento = 'Entrada'; // 'Entrada' or 'Salida'
  bool _generated = false;
  final _qrKey = GlobalKey();
  final _barcodeKey = GlobalKey();

  String get _qrData => 'SN:${_serialCtrl.text}|MOD:${_modeloCtrl.text}';

  @override
  void initState() {
    super.initState();
    _serialCtrl = TextEditingController(text: widget.initialSerial ?? '');
    _modeloCtrl = TextEditingController(text: widget.initialModelo ?? '');
    // Auto-generate if data is pre-filled from scanner
    if ((widget.initialSerial?.isNotEmpty ?? false)) {
      _generated = true;
    }
  }

  @override
  void dispose() {
    _serialCtrl.dispose();
    _modeloCtrl.dispose();
    _serialFocus.dispose();
    _modeloFocus.dispose();
    super.dispose();
  }

  void _generate() {
    if (_serialCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa el Serial Number')),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _generated = true);
  }

  Future<void> _shareQr() async {
    try {
      final boundary = _qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ImageByteFormat.png);
      final buffer = byteData!.buffer.asUint8List();

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/qr_${_serialCtrl.text}.png');
      await file.writeAsBytes(buffer);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Código QR - SN: ${_serialCtrl.text} | Modelo: ${_modeloCtrl.text}',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al compartir: $e')),
        );
      }
    }
  }

  Future<void> _shareBarcode() async {
    try {
      final boundary = _barcodeKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ImageByteFormat.png);
      final buffer = byteData!.buffer.asUint8List();

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/barcode_${_serialCtrl.text}.png');
      await file.writeAsBytes(buffer);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Código de Barras - SN: ${_serialCtrl.text} | Modelo: ${_modeloCtrl.text}',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al compartir: $e')),
        );
      }
    }
  }

  Future<void> _shareAll() async {
    try {
      final files = <XFile>[];

      // Capture QR
      if (_qrKey.currentContext != null) {
        final qrBoundary = _qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final qrImage = await qrBoundary.toImage(pixelRatio: 3.0);
        final qrByteData = await qrImage.toByteData(format: ImageByteFormat.png);
        final qrBuffer = qrByteData!.buffer.asUint8List();
        final tempDir = await getTemporaryDirectory();
        final qrFile = File('${tempDir.path}/qr_${_serialCtrl.text}.png');
        await qrFile.writeAsBytes(qrBuffer);
        files.add(XFile(qrFile.path));
      }

      // Capture barcode
      if (_barcodeKey.currentContext != null) {
        final bcBoundary = _barcodeKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final bcImage = await bcBoundary.toImage(pixelRatio: 3.0);
        final bcByteData = await bcImage.toByteData(format: ImageByteFormat.png);
        final bcBuffer = bcByteData!.buffer.asUint8List();
        final tempDir = await getTemporaryDirectory();
        final bcFile = File('${tempDir.path}/barcode_${_serialCtrl.text}.png');
        await bcFile.writeAsBytes(bcBuffer);
        files.add(XFile(bcFile.path));
      }

      if (files.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No hay códigos para compartir')),
          );
        }
        return;
      }

      await Share.shareXFiles(
        files,
        text: 'Códigos - SN: ${_serialCtrl.text} | Modelo: ${_modeloCtrl.text}',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al compartir: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Generar Código')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Pre-filled indicator
            if (widget.initialSerial != null && widget.initialSerial!.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.indigo.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.indigo.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.qr_code_scanner, color: Colors.indigo, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Datos precargados desde escáner',
                        style: TextStyle(
                          color: Colors.indigo[800],
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            // Input section
            TextField(
              controller: _serialCtrl,
              focusNode: _serialFocus,
              decoration: const InputDecoration(
                labelText: 'Serial Number (SN) *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.tag),
                hintText: 'Ej: SN-001-2024',
              ),
              textCapitalization: TextCapitalization.characters,
              onChanged: (_) => setState(() => _generated = false),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _modeloCtrl,
              focusNode: _modeloFocus,
              decoration: const InputDecoration(
                labelText: 'Modelo',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.devices),
                hintText: 'Ej: Dell OptiPlex 7090',
              ),
              onChanged: (_) => setState(() => _generated = false),
            ),
            const SizedBox(height: 12),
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
            const SizedBox(height: 16),
            // Format selector
            Text('Formato de salida', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'qr', label: Text('QR'), icon: Icon(Icons.qr_code)),
                ButtonSegment(value: 'barcode', label: Text('Barras'), icon: Icon(Icons.barcode_reader)),
                ButtonSegment(value: 'both', label: Text('Ambos'), icon: Icon(Icons.merge)),
              ],
              selected: {_selectedFormat},
              onSelectionChanged: (v) {
                setState(() {
                  _selectedFormat = v.first;
                  _generated = false;
                });
              },
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _generate,
              icon: const Icon(Icons.qr_code_2),
              label: const Text('Generar Código'),
            ),
            const SizedBox(height: 20),
            // Generated codes
            if (_generated) ...[
              const Divider(),
              const SizedBox(height: 8),
              Text(
                'Códigos generados',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              // Data preview
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Datos: $_qrData',
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Movimiento: $_movimiento',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: _movimiento == 'Entrada' ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (_selectedFormat == 'qr' || _selectedFormat == 'both')
                _buildQrSection(),
              if (_selectedFormat == 'barcode' || _selectedFormat == 'both')
                _buildBarcodeSection(),
              const SizedBox(height: 16),
              FilledButton.tonalIcon(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    builder: (ctx) => SafeArea(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ListTile(
                            leading: const Icon(Icons.qr_code_2),
                            title: const Text('Compartir QR'),
                            onTap: () { Navigator.pop(ctx); _shareQr(); },
                          ),
                          ListTile(
                            leading: const Icon(Icons.barcode_reader),
                            title: const Text('Compartir Código de Barras'),
                            onTap: () { Navigator.pop(ctx); _shareBarcode(); },
                          ),
                          ListTile(
                            leading: const Icon(Icons.merge),
                            title: const Text('Compartir Ambos'),
                            onTap: () { Navigator.pop(ctx); _shareAll(); },
                          ),
                        ],
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.share),
                label: const Text('Compartir Código'),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _saveAsset,
                icon: const Icon(Icons.save),
                label: const Text('Registrar Activo'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQrSection() {
    return RepaintBoundary(
      key: _qrKey,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text('Código QR', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              QrImageView(
                data: _qrData,
                version: QrVersions.auto,
                size: 200,
                backgroundColor: Colors.white,
              ),
              const SizedBox(height: 8),
              Text(
                _serialCtrl.text,
                style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBarcodeSection() {
    final barcode = Barcode.code128();
    final svgString = barcode.toSvg(
      _serialCtrl.text,
      width: 300,
      height: 100,
      fontHeight: 20,
    );

    return RepaintBoundary(
      key: _barcodeKey,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text('Código de Barras', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ColorFiltered(
                colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
                child: SizedBox(
                  width: 300,
                  height: 100,
                  child: InteractiveViewer(
                    child: SvgPicture.string(svgString),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _serialCtrl.text,
                style: const TextStyle(fontSize: 14, fontFamily: 'monospace', fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveAsset() {
    final serial = _serialCtrl.text.trim();
    final modelo = _modeloCtrl.text.trim();
    if (serial.isEmpty) return;

    final asset = Asset(
      serial: serial,
      modelo: modelo.isNotEmpty ? modelo : 'N/A',
      fechaRegistro: DateTime.now(),
      estado: 'Registrado',
      movimiento: _movimiento,
      departamento: '',
      usuarioAsignado: '',
    );
    Navigator.pop(context, asset);
  }
}
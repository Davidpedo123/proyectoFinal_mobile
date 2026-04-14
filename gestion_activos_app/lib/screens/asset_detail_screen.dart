import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:barcode/barcode.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/asset.dart';
import '../models/movement.dart';
import '../services/asset_provider.dart';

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

class AssetDetailScreen extends StatefulWidget {
  final Asset asset;
  const AssetDetailScreen({super.key, required this.asset});

  @override
  State<AssetDetailScreen> createState() => _AssetDetailScreenState();
}

class _AssetDetailScreenState extends State<AssetDetailScreen> {
  final _qrKey = GlobalKey();
  final _barcodeKey = GlobalKey();

  late TextEditingController _serialCtrl;
  late TextEditingController _modeloCtrl;
  late TextEditingController _deptoCtrl;
  late TextEditingController _usuarioCtrl;
  late TextEditingController _observacionesCtrl;

  String get _qrData => 'SN:${widget.asset.serial}|MOD:${widget.asset.modelo}';
  final _dateFormat = DateFormat('dd/MM/yyyy HH:mm');

  @override
  void initState() {
    super.initState();
    _serialCtrl = TextEditingController(text: widget.asset.serial);
    _modeloCtrl = TextEditingController(text: widget.asset.modelo);
    _deptoCtrl = TextEditingController(text: widget.asset.departamento);
    _usuarioCtrl = TextEditingController(text: widget.asset.usuarioAsignado);
    _observacionesCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _serialCtrl.dispose();
    _modeloCtrl.dispose();
    _deptoCtrl.dispose();
    _usuarioCtrl.dispose();
    _observacionesCtrl.dispose();
    super.dispose();
  }

  // ==================== Share methods ====================

  Future<void> _shareQr() async {
    try {
      final boundary = _qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ImageByteFormat.png);
      final buffer = byteData!.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/qr_${widget.asset.serial}.png');
      await file.writeAsBytes(buffer);
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Código QR - SN: ${widget.asset.serial} | Modelo: ${widget.asset.modelo}',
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
      final file = File('${tempDir.path}/barcode_${widget.asset.serial}.png');
      await file.writeAsBytes(buffer);
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Código de Barras - SN: ${widget.asset.serial} | Modelo: ${widget.asset.modelo}',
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
      if (_qrKey.currentContext != null) {
        final qrBoundary = _qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final qrImage = await qrBoundary.toImage(pixelRatio: 3.0);
        final qrByteData = await qrImage.toByteData(format: ImageByteFormat.png);
        final qrBuffer = qrByteData!.buffer.asUint8List();
        final tempDir = await getTemporaryDirectory();
        final qrFile = File('${tempDir.path}/qr_${widget.asset.serial}.png');
        await qrFile.writeAsBytes(qrBuffer);
        files.add(XFile(qrFile.path));
      }
      if (_barcodeKey.currentContext != null) {
        final bcBoundary = _barcodeKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final bcImage = await bcBoundary.toImage(pixelRatio: 3.0);
        final bcByteData = await bcImage.toByteData(format: ImageByteFormat.png);
        final bcBuffer = bcByteData!.buffer.asUint8List();
        final tempDir = await getTemporaryDirectory();
        final bcFile = File('${tempDir.path}/barcode_${widget.asset.serial}.png');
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
        text: 'Códigos - SN: ${widget.asset.serial} | Modelo: ${widget.asset.modelo}',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al compartir: $e')),
        );
      }
    }
  }

  void _showShareSheet() {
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
  }

  // ==================== Edit & Delete ====================

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar activo'),
        content: Text('¿Estás seguro de eliminar el activo ${widget.asset.serial}? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AssetProvider>().removeAsset(widget.asset.serial);
              Navigator.pop(context); // Return to list
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Activo ${widget.asset.serial} eliminado')),
              );
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _showAssignDialog() {
    _usuarioCtrl.text = widget.asset.usuarioAsignado;
    _deptoCtrl.text = widget.asset.departamento;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Asignar activo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _usuarioCtrl,
              decoration: const InputDecoration(
                labelText: 'Usuario asignado',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _deptoCtrl,
              decoration: const InputDecoration(
                labelText: 'Departamento',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.business),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AssetProvider>().assignAsset(
                widget.asset,
                _usuarioCtrl.text.trim(),
                _deptoCtrl.text.trim(),
              );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Activo asignado')),
              );
            },
            child: const Text('Asignar'),
          ),
        ],
      ),
    );
  }

  void _showMovimientoDialog() {
    _observacionesCtrl.clear();
    String newMov = widget.asset.movimiento == 'Entrada' ? 'Salida' : 'Entrada';
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Registrar movimiento'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Cambiar movimiento de "${widget.asset.movimiento}" a:'),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: newMov,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.swap_horiz),
                ),
                items: const [
                  DropdownMenuItem(value: 'Entrada', child: Text('Entrada')),
                  DropdownMenuItem(value: 'Salida', child: Text('Salida')),
                ],
                onChanged: (v) {
                  if (v != null) {
                    newMov = v;
                    setDialogState(() {});
                  }
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _observacionesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Observaciones (opcional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.note),
                ),
                maxLines: 2,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                final updated = widget.asset.copyWith(movimiento: newMov);
                context.read<AssetProvider>().updateAsset(updated);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Movimiento cambiado a $newMov'),
                    backgroundColor: newMov == 'Entrada' ? Colors.green : Colors.red,
                  ),
                );
              },
              child: const Text('Confirmar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final asset = widget.asset;
    final provider = context.watch<AssetProvider>();
    final assetMovements = provider.getMovementsForAsset(asset.serial);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de Activo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Compartir código',
            onPressed: _showShareSheet,
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'delete':
                  _confirmDelete();
                  break;
                case 'assign':
                  _showAssignDialog();
                  break;
                case 'movimiento':
                  _showMovimientoDialog();
                  break;
              }
            },
            itemBuilder: (ctx) => [
              const PopupMenuItem(value: 'movimiento', child: Text('Cambiar movimiento')),
              const PopupMenuItem(value: 'assign', child: Text('Asignar a usuario')),
              const PopupMenuItem(
                value: 'delete',
                child: Text('Eliminar', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Asset info card
            Card(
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
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              Text(asset.modelo, style: TextStyle(color: Colors.grey[600])),
                            ],
                          ),
                        ),
                        // Movimiento chip
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: asset.movimiento == 'Entrada'
                                ? Colors.green.withValues(alpha: 0.15)
                                : Colors.red.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                asset.movimiento == 'Entrada' ? Icons.login : Icons.logout,
                                size: 14,
                                color: asset.movimiento == 'Entrada' ? Colors.green : Colors.red,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                asset.movimiento,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: asset.movimiento == 'Entrada' ? Colors.green[800] : Colors.red[800],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    _InfoRow(label: 'Serial', value: asset.serial),
                    _InfoRow(label: 'Modelo', value: asset.modelo),
                    _InfoRow(label: 'Categoría', value: asset.categoria),
                    _InfoRow(label: 'Estado', value: asset.estado),
                    _InfoRow(label: 'Departamento', value: asset.departamento.isEmpty ? '—' : asset.departamento),
                    _InfoRow(label: 'Usuario asignado', value: asset.usuarioAsignado.isEmpty ? '—' : asset.usuarioAsignado),
                    _InfoRow(
                      label: 'Fecha registro',
                      value: _dateFormat.format(asset.fechaRegistro),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Quick actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _showMovimientoDialog,
                    icon: const Icon(Icons.swap_horiz),
                    label: const Text('Movimiento'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _showAssignDialog,
                    icon: const Icon(Icons.person_add),
                    label: const Text('Asignar'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _showShareSheet,
                    icon: const Icon(Icons.share),
                    label: const Text('Compartir'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // QR Code
            Text('Código QR', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Center(
              child: RepaintBoundary(
                key: _qrKey,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        QrImageView(
                          data: _qrData,
                          version: QrVersions.auto,
                          size: 200,
                          backgroundColor: Colors.white,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _qrData,
                          style: const TextStyle(fontSize: 10, fontFamily: 'monospace'),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Barcode
            Text('Código de Barras', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Center(
              child: RepaintBoundary(
                key: _barcodeKey,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _BarcodeWidget(serial: asset.serial),
                        const SizedBox(height: 4),
                        Text(
                          asset.serial,
                          style: const TextStyle(fontSize: 14, fontFamily: 'monospace', fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Movement history
            Text(
              'Historial de movimientos',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (assetMovements.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.history, size: 40, color: Colors.grey[400]),
                        const SizedBox(height: 8),
                        Text(
                          'Sin movimientos registrados',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              ...assetMovements.map((m) => _MovementCard(movement: m, dateFormat: _dateFormat)),
          ],
        ),
      ),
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
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}

class _MovementCard extends StatelessWidget {
  final Movement movement;
  final DateFormat dateFormat;

  const _MovementCard({required this.movement, required this.dateFormat});

  @override
  Widget build(BuildContext context) {
    final color = _getMovementColor(movement.tipoMovimiento);
    final icon = _getMovementIcon(movement.tipoMovimiento);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          movement.tipoMovimiento,
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        dateFormat.format(movement.fechaHora),
                        style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.person, size: 14, color: Colors.grey[500]),
                      const SizedBox(width: 4),
                      Text(
                        movement.usuarioSistema,
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                    ],
                  ),
                  if (movement.observaciones.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      movement.observaciones,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600], fontStyle: FontStyle.italic),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getMovementIcon(String tipo) {
    switch (tipo) {
      case 'Entrada':
        return Icons.login;
      case 'Salida':
        return Icons.logout;
      case 'Asignacion':
        return Icons.person_add;
      case 'Retiro':
        return Icons.person_remove;
      default:
        return Icons.swap_horiz;
    }
  }

  Color _getMovementColor(String tipo) {
    switch (tipo) {
      case 'Entrada':
        return Colors.green;
      case 'Salida':
        return Colors.red;
      case 'Asignacion':
        return Colors.blue;
      case 'Retiro':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}

class _BarcodeWidget extends StatelessWidget {
  final String serial;

  const _BarcodeWidget({required this.serial});

  @override
  Widget build(BuildContext context) {
    final barcode = Barcode.code128();
    final svgString = barcode.toSvg(
      serial,
      width: 280,
      height: 80,
      fontHeight: 16,
    );

    return ColorFiltered(
      colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
      child: SizedBox(
        width: 280,
        height: 80,
        child: SvgPicture.string(svgString),
      ),
    );
  }
}
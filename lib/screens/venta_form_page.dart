import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/producto.dart';
import '../models/venta.dart';
import '../providers/producto_provider.dart';
import '../providers/venta_provider.dart';
import '../utils/formatters.dart';

class VentaFormPage extends StatefulWidget {
  const VentaFormPage({super.key});

  @override
  State<VentaFormPage> createState() => _VentaFormPageState();
}

class _VentaFormPageState extends State<VentaFormPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _cantidadCtrl = TextEditingController(text: '1');
  final TextEditingController _clienteCtrl = TextEditingController();

  Producto? _productoSeleccionado;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProductoProvider>().cargarProductos();
    });
  }

  @override
  void dispose() {
    _cantidadCtrl.dispose();
    _clienteCtrl.dispose();
    super.dispose();
  }

  int get _cantidadIngresada {
    return int.tryParse(_cantidadCtrl.text.trim()) ?? 0;
  }

  double get _totalCalculado {
    final prod = _productoSeleccionado;
    if (prod == null) return 0.0;
    return prod.precio * _cantidadIngresada;
  }

  Future<void> _registrarVenta() async {
    final formValido = _formKey.currentState?.validate() ?? false;
    if (!formValido) return;

    final producto = _productoSeleccionado;
    if (producto == null || producto.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un producto válido.')),
      );
      return;
    }

    final cantidad = _cantidadIngresada;
    final total = producto.precio * cantidad;
    final clienteTexto = _clienteCtrl.text.trim();

    setState(() => _guardando = true);

    final venta = Venta(
      productoId: producto.id!,
      productoNombre: producto.nombre,
      cantidad: cantidad,
      precioUnitario: producto.precio,
      total: total,
      cliente: clienteTexto.isEmpty ? null : clienteTexto,
      fecha: DateTime.now().toIso8601String(),
    );

    final ventaProvider = context.read<VentaProvider>();
    final productoProvider = context.read<ProductoProvider>();

    final exito = await ventaProvider.registrarVenta(venta, productoProvider);

    if (!mounted) return;
    setState(() => _guardando = false);

    if (exito) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Venta registrada: $cantidad ${producto.unidad} de ${producto.nombre} (${AppFormatters.formatearMoneda(total)}).',
          ),
        ),
      );
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ventaProvider.error ?? 'No se pudo registrar la venta.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final productoProvider = context.watch<ProductoProvider>();
    final disponibles = productoProvider.productos
        .where((p) => p.stock > 0)
        .toList();

    final seleccionadoActual = disponibles.any(
      (p) => p.id == _productoSeleccionado?.id,
    )
        ? disponibles.firstWhere((p) => p.id == _productoSeleccionado?.id)
        : (disponibles.isNotEmpty ? disponibles.first : null);

    if (seleccionadoActual?.id != _productoSeleccionado?.id) {
      _productoSeleccionado = seleccionadoActual;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar venta - Lácteos'),
      ),
      body: productoProvider.cargando
          ? const Center(child: CircularProgressIndicator())
          : disponibles.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.production_quantity_limits,
                          size: 54,
                          color: Colors.grey[500],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No hay productos con stock disponible para vender.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                )
              : Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      DropdownButtonFormField<Producto>(
                        initialValue: _productoSeleccionado,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Producto disponible *',
                          prefixIcon: Icon(Icons.local_drink_outlined),
                        ),
                        items: disponibles
                            .map(
                              (prod) => DropdownMenuItem<Producto>(
                                value: prod,
                                child: Text(
                                  '${prod.nombre} (${AppFormatters.formatearMoneda(prod.precio)} · Stock: ${prod.stock} ${prod.unidad})',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          setState(() => _productoSeleccionado = value);
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Selecciona un producto.';
                          }
                          return null;
                        },
                      ),
                      if (_productoSeleccionado != null) ...[
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Precio unitario: ${AppFormatters.formatearMoneda(_productoSeleccionado!.precio)}',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                Text(
                                  'Disponible: ${_productoSeleccionado!.stock} ${_productoSeleccionado!.unidad}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _cantidadCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: 'Cantidad a vender *',
                          hintText: 'Ej. 2',
                          suffixText: _productoSeleccionado?.unidad ?? 'unidad',
                          prefixIcon: const Icon(Icons.numbers),
                        ),
                        onChanged: (_) => setState(() {}),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Ingresa la cantidad.';
                          }
                          final cant = int.tryParse(value.trim());
                          if (cant == null || cant <= 0) {
                            return 'La cantidad debe ser mayor a 0.';
                          }
                          final stockDisp = _productoSeleccionado?.stock ?? 0;
                          if (cant > stockDisp) {
                            return 'Stock insuficiente (máximo $stockDisp).';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _clienteCtrl,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          labelText: 'Cliente (opcional)',
                          hintText: 'Ej. Aprendiz / Instructor / Público',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Card(
                        color: Theme.of(context)
                            .colorScheme
                            .primaryContainer
                            .withValues(alpha: 0.45),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Total a cobrar',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              Text(
                                AppFormatters.formatearMoneda(_totalCalculado),
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: _guardando ? null : _registrarVenta,
                        icon: _guardando
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.check_circle_outline),
                        label: Text(
                          _guardando ? 'Registrando...' : 'Confirmar venta',
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
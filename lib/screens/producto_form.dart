import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/producto.dart';
import '../providers/producto_provider.dart';
import '../providers/venta_provider.dart';

class ProductoFormPage extends StatefulWidget {
  final Producto? producto;

  const ProductoFormPage({super.key, this.producto});

  @override
  State<ProductoFormPage> createState() => _ProductoFormPageState();
}

class _ProductoFormPageState extends State<ProductoFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nombreCtrl;
  late final TextEditingController _precioCtrl;
  late final TextEditingController _stockCtrl;
  late final TextEditingController _descripcionCtrl;

  static const List<String> _categorias = [
    'Quesos',
    'Bebidas Lácteas',
    'Leches',
    'Dulces Lácteos',
    'Mantequillas y Cremas',
  ];

  static const List<String> _unidades = [
    'unidad',
    'litro',
    'gramo',
    'kilogramo',
    'botella',
  ];

  late String _categoriaSeleccionada;
  late String _unidadSeleccionada;
  bool _guardando = false;

  bool get _esEdicion => widget.producto != null;

  @override
  void initState() {
    super.initState();
    final prod = widget.producto;

    _nombreCtrl = TextEditingController(text: prod?.nombre ?? '');
    _precioCtrl = TextEditingController(
      text: prod != null ? prod.precio.toStringAsFixed(0) : '',
    );
    _stockCtrl = TextEditingController(
      text: prod != null ? prod.stock.toString() : '',
    );
    _descripcionCtrl = TextEditingController(text: prod?.descripcion ?? '');

    _categoriaSeleccionada =
        (prod != null && _categorias.contains(prod.categoria))
            ? prod.categoria
            : _categorias.first;

    _unidadSeleccionada =
        (prod != null && _unidades.contains(prod.unidad))
            ? prod.unidad
            : _unidades.first;
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _precioCtrl.dispose();
    _stockCtrl.dispose();
    _descripcionCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardarProducto() async {
    final formValido = _formKey.currentState?.validate() ?? false;
    if (!formValido) return;

    final nombre = _nombreCtrl.text.trim();
    final precio = double.parse(_precioCtrl.text.trim().replaceAll(',', '.'));
    final stock = int.parse(_stockCtrl.text.trim());
    final descripcionTexto = _descripcionCtrl.text.trim();
    final descripcion = descripcionTexto.isEmpty ? null : descripcionTexto;

    setState(() => _guardando = true);

    final productoProvider = context.read<ProductoProvider>();
    final ventaProvider = context.read<VentaProvider>();

    final productoAGuardar = Producto(
      id: widget.producto?.id,
      nombre: nombre,
      categoria: _categoriaSeleccionada,
      precio: precio,
      stock: stock,
      unidad: _unidadSeleccionada,
      descripcion: descripcion,
      fechaCreacion:
          widget.producto?.fechaCreacion ?? DateTime.now().toIso8601String(),
    );

    final ok = _esEdicion
        ? await productoProvider.editarProducto(productoAGuardar)
        : await productoProvider.agregarProducto(productoAGuardar);

    if (!mounted) return;
    setState(() => _guardando = false);

    if (ok) {
      await ventaProvider.cargarDatos();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _esEdicion
                ? 'Producto actualizado correctamente.'
                : 'Producto registrado correctamente.',
          ),
        ),
      );
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            productoProvider.error ?? 'No se pudo guardar el producto.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar producto' : 'Nuevo producto'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nombreCtrl,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Nombre del producto *',
                hintText: 'Ej. Queso Campesino 500g',
                prefixIcon: Icon(Icons.inventory_2_outlined),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El nombre del producto es obligatorio.';
                }
                if (value.trim().length < 2) {
                  return 'Escribe al menos 2 caracteres.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _categoriaSeleccionada,
              decoration: const InputDecoration(
                labelText: 'Categoría *',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: _categorias
                  .map(
                    (cat) => DropdownMenuItem<String>(
                      value: cat,
                      child: Text(cat),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _categoriaSeleccionada = value);
                }
              },
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _precioCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                    ],
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Precio unitario *',
                      hintText: 'Ej. 9500',
                      prefixText: '\$ ',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Ingresa el precio.';
                      }
                      final normalizado = value.trim().replaceAll(',', '.');
                      final precio = double.tryParse(normalizado);
                      if (precio == null || precio <= 0) {
                        return 'Debe ser mayor a 0.';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _stockCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Stock inicial *',
                      hintText: 'Ej. 20',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Ingresa el stock.';
                      }
                      final stock = int.tryParse(value.trim());
                      if (stock == null || stock < 0) {
                        return 'No puede ser negativo.';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _unidadSeleccionada,
              decoration: const InputDecoration(
                labelText: 'Unidad de medida *',
                prefixIcon: Icon(Icons.straighten),
              ),
              items: _unidades
                  .map(
                    (uni) => DropdownMenuItem<String>(
                      value: uni,
                      child: Text(uni),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _unidadSeleccionada = value);
                }
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descripcionCtrl,
              maxLines: 3,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Descripción (opcional)',
                hintText: 'Detalles del lote, presentación o conservación...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _guardando ? null : _guardarProducto,
              icon: _guardando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(
                _guardando
                    ? 'Guardando...'
                    : (_esEdicion ? 'Guardar cambios' : 'Registrar producto'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/producto.dart';
import '../providers/producto_provider.dart';
import '../providers/venta_provider.dart';
import '../utils/formatters.dart';
import '../widgets/etiqueta_stock.dart';
import 'producto_form_page.dart';

class ProductosPage extends StatefulWidget {
  const ProductosPage({super.key});

  @override
  State<ProductosPage> createState() => _ProductosPageState();
}

class _ProductosPageState extends State<ProductosPage> {
  final TextEditingController _busquedaCtrl = TextEditingController();

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

  Future<void> _abrirFormulario({Producto? producto}) async {
    final resultado = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ProductoFormPage(producto: producto),
      ),
    );

    if (resultado == true && mounted) {
      await context.read<ProductoProvider>().cargarProductos();
      if (!mounted) return;
      await context.read<VentaProvider>().cargarDatos();
    }
  }

  Future<void> _confirmarYEliminar(Producto producto) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text(
          '¿Seguro que deseas eliminar "${producto.nombre}"? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true || producto.id == null || !mounted) return;

    final productoProvider = context.read<ProductoProvider>();
    final ventaProvider = context.read<VentaProvider>();

    final eliminado = await productoProvider.borrarProducto(producto.id!);
    if (!mounted) return;

    if (eliminado) {
      await ventaProvider.cargarDatos();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('"${producto.nombre}" eliminado del inventario.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            productoProvider.error ?? 'No se pudo eliminar el producto.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final productoProvider = context.watch<ProductoProvider>();
    final productos = productoProvider.productos;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Productos - Lácteos'),
        actions: [
          IconButton(
            tooltip: 'Recargar inventario',
            icon: const Icon(Icons.refresh),
            onPressed: () => productoProvider.cargarProductos(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo producto'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: TextField(
              controller: _busquedaCtrl,
              decoration: InputDecoration(
                labelText: 'Buscar por nombre o categoría',
                hintText: 'Ej. Queso, Yogurt, Leches...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _busquedaCtrl.text.isNotEmpty
                    ? IconButton(
                        tooltip: 'Limpiar búsqueda',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _busquedaCtrl.clear();
                          setState(() {});
                          productoProvider.cargarProductos(filtro: '');
                        },
                      )
                    : null,
              ),
              onChanged: (valor) {
                setState(() {});
                productoProvider.cargarProductos(filtro: valor);
              },
            ),
          ),
          Expanded(
            child: productoProvider.cargando
                ? const Center(child: CircularProgressIndicator())
                : productos.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.inventory_2_outlined,
                                size: 52,
                                color: Colors.grey[500],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _busquedaCtrl.text.trim().isEmpty
                                    ? 'No hay productos registrados todavía.'
                                    : 'No se encontraron productos con ese filtro.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => productoProvider.cargarProductos(),
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                          itemCount: productos.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final prod = productos[index];
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                prod.nombre,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                prod.categoria,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                      color: Colors.grey[700],
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        EtiquetaStock(
                                          stock: prod.stock,
                                          unidad: prod.unidad,
                                        ),
                                      ],
                                    ),
                                    if (prod.descripcion != null &&
                                        prod.descripcion!.trim().isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Text(
                                        prod.descripcion!,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium,
                                      ),
                                    ],
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          AppFormatters.formatearMoneda(
                                            prod.precio,
                                          ),
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.bold,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .primary,
                                              ),
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              tooltip: 'Editar producto',
                                              icon: const Icon(
                                                Icons.edit_outlined,
                                              ),
                                              onPressed: () => _abrirFormulario(
                                                producto: prod,
                                              ),
                                            ),
                                            IconButton(
                                              tooltip: 'Eliminar producto',
                                              icon: Icon(
                                                Icons.delete_outline,
                                                color: Colors.red.shade700,
                                              ),
                                              onPressed: () =>
                                                  _confirmarYEliminar(prod),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
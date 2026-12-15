import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/producto_provider.dart';
import '../providers/venta_provider.dart';
import '../utils/formatters.dart';
import 'venta_form_page.dart';

class VentasPage extends StatelessWidget {
  const VentasPage({super.key});

  Future<void> _refrescarTodo(BuildContext context) async {
    await context.read<VentaProvider>().cargarDatos();
    if (!context.mounted) return;
    await context.read<ProductoProvider>().cargarProductos();
  }

  Future<void> _abrirNuevaVenta(BuildContext context) async {
    final registrada = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const VentaFormPage()),
    );
    if (registrada == true && context.mounted) {
      await _refrescarTodo(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ventaProvider = context.watch<VentaProvider>();
    final ventas = ventaProvider.ventas;

    final double totalGeneral = ventas.fold(
      0.0,
      (acumulado, venta) => acumulado + venta.total,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de ventas - Lácteos'),
        actions: [
          IconButton(
            tooltip: 'Actualizar historial',
            icon: const Icon(Icons.refresh),
            onPressed: () => _refrescarTodo(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirNuevaVenta(context),
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Nueva venta'),
      ),
      body: ventaProvider.cargando
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => _refrescarTodo(context),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                children: [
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
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total acumulado de ventas',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${ventas.length} ${ventas.length == 1 ? 'venta registrada' : 'ventas registradas'}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: Colors.grey[700]),
                              ),
                            ],
                          ),
                          Text(
                            AppFormatters.formatearMoneda(totalGeneral),
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (ventas.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 48),
                      child: Column(
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 54,
                            color: Colors.grey[500],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Aún no hay ventas registradas en la base de datos.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    )
                  else
                    ...ventas.map(
                      (venta) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            leading: CircleAvatar(
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: 0.12),
                              child: Icon(
                                Icons.receipt_outlined,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            title: Text(
                              venta.productoNombre ??
                                  'Producto #${venta.productoId}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  'Cantidad: ${venta.cantidad} · Unitario: ${AppFormatters.formatearMoneda(venta.precioUnitario)}',
                                ),
                                if (venta.cliente != null &&
                                    venta.cliente!.trim().isNotEmpty)
                                  Text('Cliente: ${venta.cliente}'),
                                Text(
                                  AppFormatters.formatearFecha(venta.fecha),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                            trailing: Text(
                              AppFormatters.formatearMoneda(venta.total),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
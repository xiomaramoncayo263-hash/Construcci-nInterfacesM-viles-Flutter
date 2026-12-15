import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/producto_provider.dart';
import '../providers/venta_provider.dart';
import '../utils/formatters.dart';
import '../widgets/tarjeta_resumen.dart';
import 'productos_page.dart';
import 'venta_form_page.dart';
import 'ventas_page.dart';

class InicioPage extends StatelessWidget {
  const InicioPage({super.key});

  Future<void> _refrescarTodo(BuildContext context) async {
    await context.read<ProductoProvider>().cargarProductos();
    if (!context.mounted) return;
    await context.read<VentaProvider>().cargarDatos();
  }

  Future<void> _irARegistrarVenta(BuildContext context) async {
    final registrada = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const VentaFormPage()),
    );
    if (registrada == true && context.mounted) {
      await _refrescarTodo(context);
    }
  }

  Future<void> _irAProductos(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ProductosPage()),
    );
    if (!context.mounted) return;
    await _refrescarTodo(context);
  }

  Future<void> _irAHistorialVentas(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const VentasPage()),
    );
    if (!context.mounted) return;
    await _refrescarTodo(context);
  }

  @override
  Widget build(BuildContext context) {
    final ventaProvider = context.watch<VentaProvider>();
    final resumen = ventaProvider.resumen;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Unidad Productiva - Lácteos'),
        actions: [
          IconButton(
            tooltip: 'Actualizar resumen',
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<VentaProvider>().cargarDatos(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<VentaProvider>().cargarDatos(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Resumen operativo',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.25,
              children: [
                TarjetaResumen(
                  titulo: 'Productos activos',
                  valor: '${resumen['totalProductos'] ?? 0}',
                  icono: Icons.inventory_2_outlined,
                  color: const Color(0xFF007832),
                ),
                TarjetaResumen(
                  titulo: 'Stock bajo (<= 5)',
                  valor: '${resumen['bajoStock'] ?? 0}',
                  icono: Icons.warning_amber_rounded,
                  color: Colors.orange.shade800,
                ),
                TarjetaResumen(
                  titulo: 'Ventas de hoy',
                  valor: '${resumen['ventasHoyConteo'] ?? 0}',
                  icono: Icons.receipt_long_outlined,
                  color: Colors.blue.shade700,
                ),
                TarjetaResumen(
                  titulo: 'Ingresos hoy',
                  valor: AppFormatters.formatearMoneda(
                    (resumen['ventasHoyMonto'] as double?) ?? 0.0,
                  ),
                  icono: Icons.payments_outlined,
                  color: const Color(0xFF39A900),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Accesos rápidos',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => _irARegistrarVenta(context),
              icon: const Icon(Icons.point_of_sale),
              label: const Text('Registrar nueva venta'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => _irAProductos(context),
              icon: const Icon(Icons.storefront_outlined),
              label: const Text('Gestionar productos'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => _irAHistorialVentas(context),
              icon: const Icon(Icons.history),
              label: const Text('Ver historial de ventas'),
            ),
          ],
        ),
      ),
    );
  }
}
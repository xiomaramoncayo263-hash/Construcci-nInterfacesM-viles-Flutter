import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/venta.dart';
import 'producto_provider.dart';

class VentaProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  List<Venta> _ventas = [];
  Map<String, dynamic> _resumen = {
    'totalProductos': 0,
    'bajoStock': 0,
    'ventasHoyConteo': 0,
    'ventasHoyMonto': 0.0,
  };
  bool _cargando = false;
  String? _error;

  List<Venta> get ventas => _ventas;
  Map<String, dynamic> get resumen => _resumen;
  bool get cargando => _cargando;
  String? get error => _error;

  Future<void> cargarDatos() async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      _ventas = await _dbHelper.obtenerVentas();
      _resumen = await _dbHelper.obtenerResumenInicio();
    } catch (e) {
      _error = 'Error al cargar ventas: $e';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<bool> registrarVenta(
    Venta venta,
    ProductoProvider productoProvider,
  ) async {
    _error = null;
    try {
      await _dbHelper.registrarVenta(venta);
      await cargarDatos();
      await productoProvider.cargarProductos();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}

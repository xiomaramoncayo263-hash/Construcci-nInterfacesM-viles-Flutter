import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/producto.dart';

class ProductoProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  List<Producto> _productos = [];
  bool _cargando = false;
  String? _error;
  String _filtroActual = '';

  List<Producto> get productos => _productos;
  bool get cargando => _cargando;
  String? get error => _error;
  String get filtroActual => _filtroActual;

  Future<void> cargarProductos({String? filtro}) async {
    _cargando = true;
    _error = null;
    if (filtro != null) {
      _filtroActual = filtro;
    }
    notifyListeners();

    try {
      _productos = await _dbHelper.obtenerProductos(filtro: _filtroActual);
    } catch (e) {
      _error = 'Error al cargar productos: $e';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<bool> agregarProducto(Producto producto) async {
    _error = null;
    try {
      await _dbHelper.insertarProducto(producto);
      await cargarProductos();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> editarProducto(Producto producto) async {
    _error = null;
    try {
      await _dbHelper.actualizarProducto(producto);
      await cargarProductos();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> borrarProducto(int id) async {
    _error = null;
    try {
      await _dbHelper.eliminarProducto(id);
      await cargarProductos();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}

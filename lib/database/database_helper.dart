import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/producto.dart';
import '../models/venta.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'ventas_unidad.db');

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE productos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        categoria TEXT NOT NULL,
        precio REAL NOT NULL CHECK (precio > 0),
        stock INTEGER NOT NULL DEFAULT 0 CHECK (stock >= 0),
        unidad TEXT NOT NULL DEFAULT 'unidad',
        descripcion TEXT,
        fecha_creacion TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ventas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        producto_id INTEGER NOT NULL,
        cantidad INTEGER NOT NULL CHECK (cantidad > 0),
        precio_unitario REAL NOT NULL,
        total REAL NOT NULL,
        cliente TEXT,
        fecha TEXT NOT NULL,
        FOREIGN KEY (producto_id) REFERENCES productos(id) ON DELETE RESTRICT
      )
    ''');

    final ahora = DateTime.now().toIso8601String();
    final iniciales = [
      {
        'nombre': 'Queso Campesino 500g',
        'categoria': 'Quesos',
        'precio': 9500.0,
        'stock': 20,
        'unidad': 'unidad',
        'descripcion': 'Queso fresco prensado de leche entera',
        'fecha_creacion': ahora,
      },
      {
        'nombre': 'Yogurt Natural 1L',
        'categoria': 'Bebidas Lácteas',
        'precio': 6500.0,
        'stock': 15,
        'unidad': 'litro',
        'descripcion': 'Yogurt artesanal sin conservantes',
        'fecha_creacion': ahora,
      },
      {
        'nombre': 'Kumis Tradicional 500ml',
        'categoria': 'Bebidas Lácteas',
        'precio': 4000.0,
        'stock': 4,
        'unidad': 'unidad',
        'descripcion': 'Kumis fermentado refrigerado',
        'fecha_creacion': ahora,
      },
      {
        'nombre': 'Arequipe Artesanal 250g',
        'categoria': 'Dulces Lácteos',
        'precio': 5500.0,
        'stock': 12,
        'unidad': 'unidad',
        'descripcion': 'Dulce de leche cocido a fuego lento',
        'fecha_creacion': ahora,
      },
      {
        'nombre': 'Leche Entera Pasteurizada 1L',
        'categoria': 'Leches',
        'precio': 3800.0,
        'stock': 25,
        'unidad': 'litro',
        'descripcion': 'Leche fresca pasteurizada del día',
        'fecha_creacion': ahora,
      },
    ];

    for (final item in iniciales) {
      await db.insert('productos', item);
    }
  }

  // --- CRUD PRODUCTOS ---

  Future<int> insertarProducto(Producto producto) async {
    final db = await database;
    return await db.insert('productos', producto.toMap());
  }

  Future<List<Producto>> obtenerProductos({String? filtro}) async {
    final db = await database;
    List> maps;
    if (filtro != null && filtro.trim().isNotEmpty) {
      maps = await db.query(
        'productos',
        where: 'nombre LIKE ? OR categoria LIKE ?',
        whereArgs: ['%$filtro%', '%$filtro%'],
        orderBy: 'nombre ASC',
      );
    } else {
      maps = await db.query('productos', orderBy: 'nombre ASC');
    }
    return maps.map((m) => Producto.fromMap(m)).toList();
  }

  Future<int> actualizarProducto(Producto producto) async {
    final db = await database;
    return await db.update(
      'productos',
      producto.toMap(),
      where: 'id = ?',
      whereArgs: [producto.id],
    );
  }

  Future<int> eliminarProducto(int id) async {
    final db = await database;
    final ventasAsociadas = await db.query(
      'ventas',
      where: 'producto_id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (ventasAsociadas.isNotEmpty) {
      throw Exception('No se puede eliminar: el producto tiene ventas registradas.');
    }
    return await db.delete('productos', where: 'id = ?', whereArgs: [id]);
  }

  // --- VENTAS CON TRANSACCIÓN ATÓMICA ---

  Future<int> registrarVenta(Venta venta) async {
    final db = await database;
    return await db.transaction((txn) async {
      final prodList = await txn.query(
        'productos',
        where: 'id = ?',
        whereArgs: [venta.productoId],
      );
      if (prodList.isEmpty) {
        throw Exception('El producto seleccionado no existe.');
      }
      final stockActual = prodList.first['stock'] as int;
      if (stockActual < venta.cantidad) {
        throw Exception('Stock insuficiente. Disponible: $stockActual');
      }

      final ventaId = await txn.insert('ventas', venta.toMap());

      await txn.update(
        'productos',
        {'stock': stockActual - venta.cantidad},
        where: 'id = ?',
        whereArgs: [venta.productoId],
      );

      return ventaId;
    });
  }

  Future<List<Venta>> obtenerVentas() async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT v.*, p.nombre AS producto_nombre
      FROM ventas v
      INNER JOIN productos p ON v.producto_id = p.id
      ORDER BY v.fecha DESC
    ''');
    return maps.map((m) => Venta.fromMap(m)).toList();
  }

  Future> obtenerResumenInicio() async {
    final db = await database;
    final hoy = DateTime.now().toIso8601String().substring(0, 10);

    final totalProductosRes = await db.rawQuery('SELECT COUNT(*) AS total FROM productos');
    final bajoStockRes = await db.rawQuery('SELECT COUNT(*) AS bajos FROM productos WHERE stock <= 5');
    final ventasHoyRes = await db.rawQuery(
      "SELECT COUNT(*) AS conteo, COALESCE(SUM(total), 0) AS monto FROM ventas WHERE fecha LIKE ?",
      ['$hoy%'],
    );

    return {
      'totalProductos': (totalProductosRes.first['total'] as int?) ?? 0,
      'bajoStock': (bajoStockRes.first['bajos'] as int?) ?? 0,
      'ventasHoyConteo': (ventasHoyRes.first['conteo'] as int?) ?? 0,
      'ventasHoyMonto': (ventasHoyRes.first['monto'] as num?)?.toDouble() ?? 0.0,
    };
  }
}
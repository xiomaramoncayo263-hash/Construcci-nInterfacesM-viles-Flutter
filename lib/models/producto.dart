class Producto {
  final int? id;
  final String nombre;
  final String categoria;
  final double precio;
  final int stock;
  final String unidad;
  final String? descripcion;
  final String fechaCreacion;

  Producto({
    this.id,
    required this.nombre,
    required this.categoria,
    required this.precio,
    required this.stock,
    required this.unidad,
    this.descripcion,
    required this.fechaCreacion,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nombre': nombre,
      'categoria': categoria,
      'precio': precio,
      'stock': stock,
      'unidad': unidad,
      'descripcion': descripcion,
      'fecha_creacion': fechaCreacion,
    };
  }

  factory Producto.fromMap(Map<String, dynamic> map) {
    return Producto(
      id: map['id'] as int?,
      nombre: map['nombre'] as String,
      categoria: map['categoria'] as String,
      precio: (map['precio'] as num).toDouble(),
      stock: map['stock'] as int,
      unidad: map['unidad'] as String,
      descripcion: map['descripcion'] as String?,
      fechaCreacion: map['fecha_creacion'] as String,
    );
  }

  Producto copyWith({
    int? id,
    String? nombre,
    String? categoria,
    double? precio,
    int? stock,
    String? unidad,
    String? descripcion,
    String? fechaCreacion,
  }) {
    return Producto(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      categoria: categoria ?? this.categoria,
      precio: precio ?? this.precio,
      stock: stock ?? this.stock,
      unidad: unidad ?? this.unidad,
      descripcion: descripcion ?? this.descripcion,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    );
  }
}

class Venta {
  final int? id;
  final int productoId;
  final String? productoNombre;
  final int cantidad;
  final double precioUnitario;
  final double total;
  final String? cliente;
  final String fecha;

  Venta({
    this.id,
    required this.productoId,
    this.productoNombre,
    required this.cantidad,
    required this.precioUnitario,
    required this.total,
    this.cliente,
    required this.fecha,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'producto_id': productoId,
      'cantidad': cantidad,
      'precio_unitario': precioUnitario,
      'total': total,
      'cliente': cliente,
      'fecha': fecha,
    };
  }

  factory Venta.fromMap(Map<String, dynamic> map) {
    return Venta(
      id: map['id'] as int?,
      productoId: map['producto_id'] as int,
      productoNombre: map['producto_nombre'] as String?,
      cantidad: map['cantidad'] as int,
      precioUnitario: (map['precio_unitario'] as num).toDouble(),
      total: (map['total'] as num).toDouble(),
      cliente: map['cliente'] as String?,
      fecha: map['fecha'] as String,
    );
  }
}

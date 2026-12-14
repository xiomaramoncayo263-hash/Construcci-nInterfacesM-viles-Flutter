import 'package:flutter/material.dart';

class EtiquetaStock extends StatelessWidget {
  final int stock;
  final String unidad;

  const EtiquetaStock({
    super.key,
    required this.stock,
    required this.unidad,
  });

  @override
  Widget build(BuildContext context) {
    final bool sinStock = stock <= 0;
    final bool stockBajo = stock > 0 && stock <= 5;

    final Color colorFondo;
    final Color colorTexto;
    final String texto;

    if (sinStock) {
      colorFondo = Colors.red.shade50;
      colorTexto = Colors.red.shade800;
      texto = 'Agotado (0 $unidad)';
    } else if (stockBajo) {
      colorFondo = Colors.orange.shade50;
      colorTexto = Colors.orange.shade900;
      texto = 'Bajo: $stock$unidad';
    } else {
      colorFondo = Colors.green.shade50;
      colorTexto = Colors.green.shade800;
      texto = 'Stock: $stock$unidad';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colorFondo,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorTexto.withValues(alpha: 0.3)),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: colorTexto,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
import 'package:intl/intl.dart';

class AppFormatters {
  static final NumberFormat _moneda = NumberFormat.currency(
    locale: 'es_CO',
    symbol: '\$',
    decimalDigits: 0,
  );

  static String formatearMoneda(double valor) {
    return _moneda.format(valor);
  }

  static String formatearFecha(String isoFecha) {
    try {
      final fecha = DateTime.parse(isoFecha);
      return DateFormat('dd/MM/yyyy HH:mm').format(fecha);
    } catch (_) {
      return isoFecha;
    }
  }
}

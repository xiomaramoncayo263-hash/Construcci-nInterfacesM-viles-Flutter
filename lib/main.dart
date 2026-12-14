import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/producto_provider.dart';
import 'providers/venta_provider.dart';
import 'utils/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VentasUnidadApp());
}

class VentasUnidadApp extends StatelessWidget {
  const VentasUnidadApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ProductoProvider()..cargarProductos(),
        ),
        ChangeNotifierProvider(
          create: (_) => VentaProvider()..cargarDatos(),
        ),
      ],
      child: MaterialApp(
        title: 'Ventas Unidad Productiva - Lácteos',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: Center(
            child: Text('Configuración de Providers y Tema lista (Hito 3)'),
          ),
        ),
      ),
    );
  }
}
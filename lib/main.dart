import 'package:flutter/material.dart';
import 'page/dashboard_page.dart';
void main() {
  runApp(const MyApp());
}

// Cambiamos a StatefulWidget para poder actualizar el color de toda la app
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // tema claro por defecto
  ThemeMode _themeMode = ThemeMode.light;

  void _cambiarTema() {
    setState(() {
      if (_themeMode == ThemeMode.light) {
        _themeMode = ThemeMode.dark;
      } else {
        _themeMode = ThemeMode.light;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora IMC',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode, 
      
      // Diseño del modo claro
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple, 
          brightness: Brightness.light,
        ),
      ),
      
      // Diseño del modo oscuro
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      
      //    home: const HomePage(), 
      

      home: DashboardPage(
        cambiarTema: _cambiarTema, 
        esModoOscuro: _themeMode == ThemeMode.dark,
      ),
    );
  }
}
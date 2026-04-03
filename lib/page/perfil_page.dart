import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PerfilPage extends StatefulWidget {
  const PerfilPage({super.key});

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  final TextEditingController _edadController = TextEditingController();
  final TextEditingController _alturaController = TextEditingController();
  final TextEditingController _pesoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  // Función para LEER los datos al abrir la pantalla
  Future<void> _cargarDatos() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (prefs.getInt('edad') != null) _edadController.text = prefs.getInt('edad').toString();
      if (prefs.getDouble('altura') != null) _alturaController.text = prefs.getDouble('altura').toString();
      if (prefs.getDouble('peso') != null) _pesoController.text = prefs.getDouble('peso').toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mi Perfil")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _edadController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Edad"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _alturaController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Altura (cm)"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _pesoController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Peso (kg)"),
            ),
            const SizedBox(height: 30),
            
            // Botón para GUARDAR los datos
            ElevatedButton(
              onPressed: () async {
                final prefs = await SharedPreferences.getInstance();
                // Usamos tryParse por si el usuario deja el campo vacío
                await prefs.setInt('edad', int.tryParse(_edadController.text) ?? 0);
                await prefs.setDouble('altura', double.tryParse(_alturaController.text) ?? 0.0);
                await prefs.setDouble('peso', double.tryParse(_pesoController.text) ?? 0.0);
                
                if (context.mounted) {
                  Navigator.pop(context); // Regresamos al Dashboard
                }
              },
              child: const Text("Guardar Datos"),
            )
          ],
        ),
      ),
    );
  }
}
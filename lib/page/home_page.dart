import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // NECESARIO PARA EL HAPTIC FEEDBACK (RETO EXTRA)
import 'package:salud/model/user.dart';
import 'package:salud/controller/bmi_calculator.dart';
import 'package:salud/page/result_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Variables de estado en lugar de TextControllers
  int _age = 25;
  double _weight = 70.0;
  double _height = 170.0;
  List<bool> _genderSelections = [true, false]; // [Hombre, Mujer]
  TextEditingController ageController = TextEditingController();
  TextEditingController weightController = TextEditingController();
  bool get _isMale => _genderSelections[0];

  @override
  void initState() {
    super.initState();
    ageController.text = _age.toString();
    weightController.text = _weight.toString();
    _cargarDatosUsuario();
  }

  Future<void> _cargarDatosUsuario() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (prefs.getInt('edad') != null) {
        _age = prefs.getInt('edad')!;
        ageController.text = _age.toString(); 
      }
      if (prefs.getDouble('altura') != null)
        _height = prefs.getDouble('altura')!;
      if (prefs.getDouble('peso') != null) {
        _weight = prefs.getDouble('peso')!;
        weightController.text = _weight.toString(); 
      }
    });
  }

  // --- WIDGET PERSONALIZADO PARA BOTONES DE INCREMENTO/DECREMENTO ---
  Widget _buildCounterCard(
    String title,
    String unit,
    num value,
    TextEditingController controller,
    VoidCallback onMinus,
    VoidCallback onPlus,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                SizedBox(
                  width: 60, // Ancho pequeño para que parezca un número
                  child: TextField(
                    controller: controller,
                    keyboardType:
                        TextInputType.number, // Solo teclado numérico 1️⃣
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                    ), 
                    onChanged: (valor) {
                      num? nuevoValor = num.tryParse(valor);
                      if (nuevoValor != null) {
                        setState(() {
                          if (title == 'Edad') _age = nuevoValor.toInt();
                          if (title == 'Peso') _weight = nuevoValor.toDouble();
                        });
                      }
                    },
                  ),
                ),
                Text(
                  unit,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FloatingActionButton.small(
                  heroTag: '${title}_minus',
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    onMinus();
                    controller.text = (title == 'Edad' ? _age : _weight)
                        .toString(); 
                  },
                  backgroundColor: Colors.teal.shade300,
                  child: const Icon(Icons.remove, color: Colors.white),
                ),
                const SizedBox(width: 20),
                FloatingActionButton.small(
                  heroTag: '${title}_plus',
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    onPlus();
                    controller.text = (title == 'Edad' ? _age : _weight)
                        .toString(); 
                  },
                  backgroundColor: Colors.teal,
                  child: const Icon(Icons.add, color: Colors.white),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- FUNCIÓN DE CÁLCULO CON ANIMACIÓN DE CARGA ---
  void _calcularIMC() async {
    _age = int.tryParse(ageController.text) ?? _age;
    _weight = double.tryParse(weightController.text) ?? _weight;
    // 1. Mostrar diálogo de carga 
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          const Center(child: CircularProgressIndicator(color: Colors.teal)),
    );

    await Future.delayed(const Duration(milliseconds: 1200));

    // cerrar
    if (mounted) Navigator.pop(context);

    //  calculo
    final user = UserDetails(
      age: _age,
      weight: _weight,
      height: _height,
      gender: _isMale,
    );

    final calculator = BmiCalculator();
    final double resultIMC = calculator.calculate(user);
    final String interpretation = calculator.getInterpretation(resultIMC);
    final int caloriasTMB = calculator.calculateTMB(user);
    final double porcentajeGrasa = calculator.calculateBodyFat(resultIMC, user);

    // vibrar si hay obesidad
    if (resultIMC >= 30) {
      HapticFeedback.heavyImpact();
    }

    if (mounted) {
      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => ResultPage(
            imc: resultIMC,
            state: interpretation,
            isMale: _isMale,
            tmb: caloriasTMB,
            grasa: porcentajeGrasa,
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculadora IMC'),
        backgroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // genero
            Center(
              child: ToggleButtons(
                isSelected: _genderSelections,
                onPressed: (int index) {
                  setState(() {
                    for (int i = 0; i < _genderSelections.length; i++) {
                      // Si i es igual al índice que tocamos, se vuelve true, los demás false
                      _genderSelections[i] = (i == index);
                    }
                  });
                },
                borderRadius: BorderRadius.circular(20),
                selectedColor: Colors.white,
                fillColor: _isMale ? Colors.blue : Colors.pink,
                children: const [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                    child: Row(
                      children: [
                        Icon(Icons.male),
                        SizedBox(width: 5),
                        Text('Hombre'),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                    child: Row(
                      children: [
                        Icon(Icons.female),
                        SizedBox(width: 5),
                        Text('Mujer'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ESTATURA
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text(
                      'Estatura',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          _height.round().toString(),
                          style: const TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(' cm', style: TextStyle(fontSize: 20)),
                      ],
                    ),
                    Slider(
                      value: _height,
                      min: 40.0,
                      max: 220.0,
                      activeColor: Colors.teal,
                      inactiveColor: Colors.teal.shade100,
                      onChanged: (double newValue) {
                        setState(() {
                          _height = newValue;
                        });
                        // Reto Extra: Vibración ligera al mover el slider
                        if (newValue.round() % 5 == 0) {
                          HapticFeedback.selectionClick();
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // --- PESO Y EDAD: BOTONES
            Row(
              children: [
                Expanded(
                  child: _buildCounterCard(
                    'Peso',
                    'kg',
                    _weight,
                    weightController, 
                    () => setState(() {
                      if (_weight > 20) _weight--;
                    }), // onMinus
                    () => setState(() {
                      _weight++;
                    }), // onPlus
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildCounterCard(
                    'Edad',
                    'años',
                    _age,
                    ageController, //pasamos el controlador de la edad
                    () => setState(() {
                      if (_age > 1) _age--;
                    }), 
                    () => setState(() {
                      _age++;
                    }), 
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            // --- BOTÓN CALCULAR ---
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 20),
                backgroundColor: Colors.teal,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: _calcularIMC,
              child: const Text(
                'CALCULAR IMC',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

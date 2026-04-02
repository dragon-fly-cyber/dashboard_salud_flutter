import 'package:flutter/material.dart';
import '../controller/bmi_calculator.dart';
import 'video_widget.dart';
import 'package:lottie/lottie.dart';

class ResultPage extends StatelessWidget {
  final double imc;
  final String state;
  final bool isMale;
  final int tmb;
  final double grasa;

  const ResultPage({
    super.key,
    required this.imc,
    required this.state,
    required this.isMale,
    required this.tmb,
    required this.grasa,
  });

  // 1. Generamos la guía breve según la categoría
  String _getGuiaBreve(String categoria) {
    switch (categoria) {
      case 'Bajo peso':
        return 'Tu peso está por debajo de lo ideal. Considera consultar a un nutriólogo para un plan de alimentación adecuado.';
      case 'Peso Saludable':
        return '¡Excelente trabajo! Mantén tu dieta equilibrada y sigue haciendo ejercicio regularmente.';
      case 'Sobrepeso':
        return 'Estás un poco por encima de tu peso ideal. Intenta aumentar tu actividad física y reducir los alimentos procesados.';
      case 'Obesidad I':
      case 'Obesidad II':
      case 'Obesidad III':
        return 'Tu salud podría estar en riesgo. Es muy recomendable buscar asesoría médica y nutricional para diseñar un plan personalizado.';
      default:
        return 'Mantén hábitos saludables.';
    }
  }

  String _getVideoPath(String categoria) {
    switch (categoria) {
      case 'Bajo peso':
        return 'assets/videos/obesidad1.mp4';

      case 'Peso Saludable':
        return 'assets/videos/obesidad1.mp4';

      case 'Sobrepeso':
        return 'assets/videos/obesidad1.mp4';

      case 'Obesidad I':
      case 'Obesidad II':
      case 'Obesidad III':
        return 'assets/videos/obesidad3.mp4';

      default:
        return 'assets/videos/obesidad3.mp4';
    }
  }

  String _getLottiePath(String categoria) {
    switch (categoria) {
      case 'Bajo peso':
        return 'assets/lottie/correr.json';
      case 'Peso Saludable':
        return 'assets/lottie/abdominal.json';
      case 'Sobrepeso':
      case 'Obesidad I':
      case 'Obesidad II':
      case 'Obesidad III':
        return 'assets/lottie/ciclismo.json';
      default:
        return 'assets/lottie/cora.json';
    }
  }

  Color _getColor(String? colorText) {
    switch (colorText) {
      case 'green':
        return Colors.green;
      case 'orange':
        return Colors.orange;
      case 'red':
        return Colors.red;
      case 'deepOrange':
        return Colors.deepOrange;
      case 'purple':
        return Colors.purple;
      case 'blue':
        return Colors.blue;
      default:
        return Colors.teal;
    }
  }



  @override
  Widget build(BuildContext context) {
    final calculadora = BmiCalculator();
    final estilos = calculadora.estilosCategoria[state];

    final colorEstado = _getColor(estilos?['color']);
    final guia = _getGuiaBreve(state);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(isMale ? Icons.male : Icons.female, color: Colors.white),
            const SizedBox(width: 10),
            const Text('Tus resultados'),
          ],
        ),
        backgroundColor: colorEstado,
      ),

      // envolvemos todo dentro de un singlechildscrollview
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icono gigante
                //Icon(iconoEstado, size: 100, color: colorEstado),
                // Animación Lottie
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Colors.white, // Fondo claro para que resalte
                    shape: BoxShape
                        .circle, // Convierte el contenedor en un círculo
                  ),
                  child: Transform.scale(
                    scale: 1.8,
                    child: Lottie.asset(_getLottiePath(state), height: 150),
                  ),
                ),

                const SizedBox(height: 20),

                // Número del IMC
                Text(
                  imc.toStringAsFixed(1),
                  style: TextStyle(
                    fontSize: 80,
                    fontWeight: FontWeight.bold,
                    color: colorEstado,
                  ),
                ),

                Text(
                  state.toUpperCase(),
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: colorEstado,
                  ),
                ),

                const SizedBox(height: 30),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    //tarjeta calorias
                    Expanded(
                      child: Card(
                        elevation: 3,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.local_fire_department,
                                color: Colors.orange,
                                size: 30,
                              ),
                              const SizedBox(height: 5),
                              const Text(
                                'Metabolismo',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                '$tmb kcal',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 15),
                    //tarjeta grasa corporal
                    Expanded(
                      child: Card(
                        elevation: 3,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.water_drop,
                                color: Colors.yellow,
                                size: 30,
                              ),
                              const SizedBox(height: 5),
                              const Text(
                                'Grasa Corp.',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                '$grasa %',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),
                // Tarjeta con la guía breve
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        const Text(
                          'Guía de Salud:',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          guia,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Video educativo
                VideoWidget(videoPath: _getVideoPath(state)),

                const SizedBox(height: 20),

                // Botón para recalcular
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('RECALCULAR'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 15,
                    ),
                    backgroundColor: colorEstado,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

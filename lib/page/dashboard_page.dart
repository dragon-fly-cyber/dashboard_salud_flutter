import 'package:flutter/material.dart'; //diseño basico
import 'package:salud/page/home_page.dart'; //pagina del imc
import 'package:salud/page/perfil_page.dart';//datos del perfil
import 'dart:async'; //para escuchar los datos de los sensores en tiempo real 
import 'package:fl_chart/fl_chart.dart'; //graficas
import 'package:flutter/foundation.dart' show kIsWeb; //para saber si se ejecuta en un navegador o en un dispositivo movil

// archivos de logica
import 'package:salud/controller/sensores.dart';
import 'package:salud/controller/salud_service.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:pedometer/pedometer.dart';
import 'package:geolocator/geolocator.dart';

class DashboardPage extends StatefulWidget {
  final VoidCallback cambiarTema;
  final bool esModoOscuro;

  const DashboardPage({
    super.key,
    required this.cambiarTema,
    required this.esModoOscuro,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // ------------------------ VARIABLES DE ESTADO ------------------------
  int _calorias = 0, _proteinas = 0, _carbos = 0, _mlAgua = 0;
  final int _metAgua = 2000;
  List<double> _historialVelocidades = [0, 0, 0, 0, 0, 0];

  String _postura = "Calculando...";
  String _pasosTelefono = "Cargando...";
  String _pasosReloj = "Cargando...";
  String _velocidadGps = "0.0";

  StreamSubscription<AccelerometerEvent>? _acelerometroSub;
  StreamSubscription<StepCount>? _stepCountStream;
  StreamSubscription<Position>? _positionStream;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      _inicializarServicios();
    }
  }

  // feedback (errores)
  void _mostrarAlerta(String mensaje, {bool esError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: esError ? Colors.redAccent : Colors.teal,
        behavior: SnackBarBehavior.floating, 
      ),
    );
  }

  // llamamos a la logica
  Future<void> _inicializarServicios() async {
    bool permisosHardware = await SensoresService.pedirPermisos();
    if (permisosHardware) {
      _iniciarPodometroNativo();
      _iniciarGPSNativo();
    } else {
      setState(() {
        _pasosTelefono = "Sin permiso";
        _velocidadGps = "Sin GPS";
      });
      _mostrarAlerta("Permisos de hardware denegados", esError: true);
    }

    _iniciarSensorPostura();
    _conectarApiSalud();
  }

  void _iniciarPodometroNativo() {
    _stepCountStream = SensoresService.escucharPasos().listen(
      (StepCount event) {
        if (mounted) setState(() => _pasosTelefono = event.steps.toString());
      },
      onError: (error) {
        setState(() => _pasosTelefono = "Error");
        _mostrarAlerta("Falló la lectura del podómetro", esError: true);
      },
    );
  }

  void _iniciarGPSNativo() {
    _positionStream = SensoresService.escucharGPS().listen(
      (Position position) {
        if (mounted) {
          setState(() {
            double kmh = position.speed * 3.6;
            _velocidadGps = kmh.toStringAsFixed(1);
            _historialVelocidades.add(kmh);
            if (_historialVelocidades.length > 6) _historialVelocidades.removeAt(0);
          });
        }
      },
      onError: (error) {
        _mostrarAlerta("Se perdió la señal GPS", esError: true);
      }
    );
  }

  void _iniciarSensorPostura() {
    _acelerometroSub = SensoresService.escucharPostura().listen((evento) {
      String nuevaPostura = SensoresService.interpretarPostura(evento);
      if (nuevaPostura != _postura) {
        setState(() => _postura = nuevaPostura);
      }
    });
  }

  // cnsumo del servicio de Smartwatch
  Future<void> _conectarApiSalud() async {
    bool autorizado = await SaludService.solicitarPermisos();
    if (autorizado) {
      _consultarDatosDelReloj();
    } else {
      setState(() => _pasosReloj = "Sin acceso API");
      _mostrarAlerta("No se enlazó el Smartwatch", esError: true);
    }
  }

  Future<void> _consultarDatosDelReloj() async {
    setState(() => _pasosReloj = "Consultando...");
    try {
      String pasos = await SaludService.obtenerPasosReloj();
      if (mounted) {
        setState(() => _pasosReloj = pasos);
        _mostrarAlerta("Smartwatch sincronizado correctamente");
      }
    } catch (e) {
      if (mounted) {
        setState(() => _pasosReloj = "Error de API");
        _mostrarAlerta(e.toString(), esError: true);
      }
    }
  }

  @override
  void dispose() {
    _acelerometroSub?.cancel();
    _stepCountStream?.cancel();
    _positionStream?.cancel();
    super.dispose();
  }

  // ------------------ MENUS (Nutricion y Agua) ----------------------
  void _mostrarMenuNutricion() {
    TextEditingController calController = TextEditingController();
    TextEditingController protController = TextEditingController();
    TextEditingController carbController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Registrar Comida"),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: calController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Calorías (kcal)", 
                    icon: Icon(Icons.local_fire_department, color: Colors.orange)
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: protController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Proteínas (g)", 
                    icon: Icon(Icons.fitness_center, color: Colors.red)
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: carbController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Carbohidratos (g)", 
                    icon: Icon(Icons.breakfast_dining, color: Colors.brown)
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar"),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _calorias += int.tryParse(calController.text) ?? 0;
                  _proteinas += int.tryParse(protController.text) ?? 0;
                  _carbos += int.tryParse(carbController.text) ?? 0;
                });
                Navigator.pop(context);
              },
              child: const Text("Guardar"),
            ),
          ],
        );
      },
    );
  }

  void _mostrarMenuAgua() {
    TextEditingController customController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("¿Qué tomaste?"),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.local_drink, color: Colors.blue),
                  title: const Text("Vaso pequeño"),
                  subtitle: const Text("250 ml"),
                  onTap: () {
                    _sumarAgua(250);
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.water, color: Colors.blue),
                  title: const Text("Botella estándar"),
                  subtitle: const Text("500 ml"),
                  onTap: () {
                    _sumarAgua(500);
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.coffee_maker, color: Colors.blue),
                  title: const Text("Termo grande"),
                  subtitle: const Text("1000 ml"),
                  onTap: () {
                    _sumarAgua(1000);
                    Navigator.pop(context);
                  },
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: customController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: "Otra cantidad (ml)",
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        icon: const Icon(Icons.add_circle, color: Colors.blue, size: 40),
                        onPressed: () {
                          int? cantidad = int.tryParse(customController.text);
                          if (cantidad != null && cantidad > 0) {
                            _sumarAgua(cantidad);
                          }
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.refresh, color: Colors.red),
                  title: const Text("Reiniciar contador"),
                  onTap: () {
                    _sumarAgua(-_mlAgua);
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _sumarAgua(int cantidad) {
    setState(() {
      _mlAgua += cantidad;
      if (_mlAgua < 0) _mlAgua = 0;
    });

    if (_mlAgua == _metAgua) {
      _mostrarAlerta('¡Felicidades! Alcanzaste tu meta de agua');
    } else if (_mlAgua >= 3500 && cantidad > 0) {
      _mostrarAlerta('Alerta: La SOBREHIDRATACIÓN puede ser peligrosa', esError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mi Salud"),
        backgroundColor: Colors.teal,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _consultarDatosDelReloj, 
            tooltip: 'Sincronizar Smartwatch',
          ),
          IconButton(
            icon: Icon(widget.esModoOscuro ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.cambiarTema,
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const PerfilPage()));
            },
          ),
        ],
      ),
      // GridView para diseño organizado en 2 columnas
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
        children: [
          Hero(
            tag: 'icono_imc',
            child: TarjetaSalud(
              titulo: "Calculadora IMC",
              icono: Icons.calculate,
              colorBase: Colors.teal,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const HomePage())),
            ),
          ),
          TarjetaSalud(
            titulo: "Pasos (Celular)", 
            icono: Icons.directions_walk, 
            colorBase: Colors.green, 
            valorDesplegado: _pasosTelefono, 
            onTap: () {}
          ),
          TarjetaSalud(
            titulo: "Pasos (Reloj)", 
            icono: Icons.watch, 
            colorBase: Colors.lightGreen, 
            valorDesplegado: _pasosReloj, 
            onTap: _consultarDatosDelReloj
          ),
          TarjetaSalud(
            titulo: "Postura", 
            icono: Icons.screen_rotation, 
            colorBase: Colors.orange, 
            valorDesplegado: _postura, 
            onTap: () {}
          ),
          TarjetaSalud(
            titulo: "GPS Velocidad", 
            icono: Icons.speed, 
            colorBase: Colors.redAccent, 
            valorDesplegado: "$_velocidadGps km/h", 
            onTap: () {},
            widgetExtra: SizedBox(
              height: 40, 
              width: double.infinity,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false), 
                  titlesData: const FlTitlesData(show: false), 
                  borderData: FlBorderData(show: false), 
                  lineBarsData: [
                    LineChartBarData(
                      spots: _historialVelocidades.asMap().entries.map((e) {
                        return FlSpot(e.key.toDouble(), e.value);
                      }).toList(),
                      isCurved: true, 
                      color: Colors.redAccent,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: false), 
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.redAccent.withOpacity(0.3), 
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          TarjetaSalud(
            titulo: "Agua", 
            icono: Icons.water_drop, 
            colorBase: Colors.blue, 
            valorDesplegado: "$_mlAgua ml", 
            onTap: () => _sumarAgua(250),
            onLongPress: () => _mostrarMenuAgua(),
            widgetExtra: Column(
              children: [
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: (_mlAgua / _metAgua).clamp(0.0, 1.0),
                    backgroundColor: Colors.blue.withOpacity(0.2),
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                    minHeight: 10,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "${((_mlAgua / _metAgua) * 100).toInt()}%", 
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)
                ),
              ],
            ),
          ),
          TarjetaSalud(
            titulo: "Nutrición", 
            icono: Icons.restaurant, 
            colorBase: Colors.orangeAccent, 
            valorDesplegado: "$_calorias kcal", 
            onTap: () => _mostrarMenuNutricion(), 
            widgetExtra: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text("P: ${_proteinas}g", style: const TextStyle(fontSize: 13, color: Colors.red, fontWeight: FontWeight.bold)),
                Text("C: ${_carbos}g", style: const TextStyle(fontSize: 13, color: Colors.brown, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

//  Widget Personalizado Reutilizable.
// combinado con AnimatedScale 
class TarjetaSalud extends StatefulWidget {
  final String titulo;
  final IconData icono;
  final Color colorBase;
  final String? valorDesplegado;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final Widget? widgetExtra;

  const TarjetaSalud({
    super.key,
    required this.titulo,
    required this.icono,
    required this.colorBase,
    required this.onTap,
    this.valorDesplegado,
    this.onLongPress,
    this.widgetExtra,
  });

  @override
  _TarjetaSaludState createState() => _TarjetaSaludState();
}

class _TarjetaSaludState extends State<TarjetaSalud> {
  bool activo = false;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTap: () {
          setState(() => activo = !activo);
          Future.delayed(const Duration(milliseconds: 200), () {
            if (mounted) setState(() => activo = !activo);
          });
          widget.onTap();
        },
        onLongPress: widget.onLongPress,
        child: AnimatedScale(
          scale: activo ? 1.05 : 1.0,
          duration: const Duration(milliseconds: 200),
          
          child: Card(
            elevation: activo ? 8 : 2, // Se levanta al presionar
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: widget.colorBase.withOpacity(0.5), width: 1.5),
            ),
            color: activo
                ? widget.colorBase.withOpacity(0.3)
                : Theme.of(context).cardColor, // Se adapta al tema
            
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(widget.icono, size: 35, color: widget.colorBase),
                  const SizedBox(height: 5),
                  Text(
                    widget.titulo,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis, // Evita que textos largos rompan la UI
                  ),
                  if (widget.valorDesplegado != null) ...[
                    const SizedBox(height: 5),
                    Text(
                      widget.valorDesplegado!,
                      style: TextStyle(
                        fontSize: 16,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (widget.widgetExtra != null) ...[
                    const SizedBox(height: 5),
                    widget.widgetExtra!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
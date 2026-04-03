import 'package:pedometer/pedometer.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:permission_handler/permission_handler.dart';

// modulo para el manejo de Hardware Nativo.
class SensoresService {
  
  // permisos para sensores y GPS
  static Future<bool> pedirPermisos() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.activityRecognition,
      Permission.locationWhenInUse,
    ].request();

    return statuses[Permission.activityRecognition]!.isGranted &&
           statuses[Permission.locationWhenInUse]!.isGranted;
  }

  // Retorna el flujo de datos del podómetro
  static Stream<StepCount> escucharPasos() {
    return Pedometer.stepCountStream;
  }

  // Retorna el flujo de datos del GPS con configuración optimizada
  static Stream<Position> escucharGPS() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high, 
        distanceFilter: 1,
      ),
    );
  }

  // Retorna el flujo del giroscopio/acelerómetro
  static Stream<AccelerometerEvent> escucharPostura() {
    return accelerometerEventStream();
  }

  // loogica matematica 
  static String interpretarPostura(AccelerometerEvent evento) {
    if (evento.y > 8.5) return "De pie";
    if (evento.z > 8.5 || evento.z < -8.5) return "Acostado";
    return "Inclinado";
  }
}
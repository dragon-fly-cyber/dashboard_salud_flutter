import 'package:health/health.dart'; //api del smartwach

class SaludService {
  
  // Solicita los permisos necesarios a Google Fit / Apple Health
  static Future<bool> solicitarPermisos() async {
    Health().configure();
    var tiposDeDatos = [
      HealthDataType.STEPS,
      HealthDataType.ACTIVE_ENERGY_BURNED,
    ];
    return await Health().requestAuthorization(tiposDeDatos);
  }

  // Consulta los datos del reloj y maneja sus propios errores lógicos
  static Future<String> obtenerPasosReloj() async {
    final ahora = DateTime.now();
    final medianoche = DateTime(ahora.year, ahora.month, ahora.day);

    try {
      int? pasosTotales = await Health().getTotalStepsInInterval(medianoche, ahora);
      return (pasosTotales ?? 0).toString();
    } catch (e) {
      // Lanzamos la excepción para que la UI decida cómo mostrar el error
      throw Exception("No se pudo sincronizar con el Smartwatch.");
    }
  }
}
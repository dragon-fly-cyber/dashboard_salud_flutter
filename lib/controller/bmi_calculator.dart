import '/model/user.dart';

class BmiCalculator {
  // calcular el tmb: calorias
  int calculateTMB(UserDetails user){
    double tmb;
    if(user.gender){//sin es hombre
      tmb = (10 * user.weight)+(6.25*user.height)-(5*user.age)+5;
    }else{//si es mujer
      tmb = (10 * user.weight)+(6.25*user.height)-(5*user.age)-161;
    }
    return tmb.round();
  }

  //calcular grasa corporal
  double calculateBodyFat(double bmi, UserDetails user){
    int genderValue = user.gender ? 1 : 0; //1 hombre, 0 mujer
    double bodyFat = (1.20*bmi)+(0.23*user.age)-(10.8*genderValue)-5.4;

    //no negativos
    if(bodyFat <0) return 0.0;

    return double.parse(bodyFat.toStringAsFixed(1));
  }
  double calculate(UserDetails user) {
    //validar valores
    if (user.height <= 0 || user.weight <= 0) {
      throw Exception('Altura y peso deben ser mayores a 0');
    }

    //convertimos de cm a metros
    double heightInMeters = user.height / 100;

    //formula IMC
    double bmi = user.weight / (heightInMeters * heightInMeters);

    //redondear a 1 decimal
    return double.parse(bmi.toStringAsFixed(1));
  }

  String getInterpretation(double bmi) {
    if (bmi >= 40) {
      return 'Obesidad III';
    } else if (bmi >= 35) {
      return 'Obesidad II';
    } else if (bmi >= 30) {
      return 'Obesidad I';
    } else if (bmi >= 25) {
      return 'Sobrepeso';
    } else if (bmi >= 18.5) {
      return 'Peso Saludable';
    } else {
      return 'Bajo peso';
    }
  }

  final Map<String, Map<String, String>> estilosCategoria = {
    'Peso Saludable': {'color': 'green', 'icono': 'check_circle'},

    'Sobrepeso': {'color': 'orange', 'icono': 'warning'},

    'Obesidad I': {'color': 'red', 'icono': 'error'},

    'Obesidad II': {'color': 'deepOrange', 'icono': 'error'},

    'Obesidad III': {'color': 'purple', 'icono': 'dangerous'},

    'Bajo peso': {'color': 'blue', 'icono': 'info'},
  };
}

import '../../core/constants.dart';
import '../enums.dart';

class TargetsNutricionales {
  final int tdeeKcal;
  final int targetKcalDia;
  final int targetGCho;
  final int targetGPro;
  final int targetGGra;

  const TargetsNutricionales({
    required this.tdeeKcal,
    required this.targetKcalDia,
    required this.targetGCho,
    required this.targetGPro,
    required this.targetGGra,
  });
}

class TdeeCalculator {
  static double calcularTmb({
    required Sexo sexo,
    required double pesoKg,
    required int alturaCm,
    required int edad,
  }) {
    return sexo == Sexo.hombre
        ? tmbHombre(pesoKg, alturaCm, edad)
        : tmbMujer(pesoKg, alturaCm, edad);
  }

  static double calcularTdee({
    required double tmb,
    required Actividad actividad,
  }) {
    return tmb * factoresActividad[actividad]!;
  }

  static TargetsNutricionales calcularTargets({
    required Sexo sexo,
    required int edad,
    required double pesoKg,
    required int alturaCm,
    required Actividad actividad,
    required Objetivo objetivo,
  }) {
    final tmb = calcularTmb(
      sexo: sexo,
      pesoKg: pesoKg,
      alturaCm: alturaCm,
      edad: edad,
    );
    final tdee = calcularTdee(tmb: tmb, actividad: actividad);
    final ajuste = ajusteObjetivoKcal[objetivo]!;
    final targetKcal = tdee + ajuste;

    final split = splitsMacros[objetivo]!;
    // 1 g CHO = 4 kcal · 1 g PRO = 4 kcal · 1 g GRA = 9 kcal
    final gCho = (targetKcal * split.cho / 4).round();
    final gPro = (targetKcal * split.pro / 4).round();
    final gGra = (targetKcal * split.gra / 9).round();

    return TargetsNutricionales(
      tdeeKcal: tdee.round(),
      targetKcalDia: targetKcal.round(),
      targetGCho: gCho,
      targetGPro: gPro,
      targetGGra: gGra,
    );
  }
}

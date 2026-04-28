import '../enums.dart';

class UserProfile {
  final Sexo sexo;
  final int edad;
  final double pesoKg;
  final int alturaCm;
  final Actividad actividad;
  final Objetivo objetivo;
  final int tdeeKcal;
  final int targetKcalDia;
  final int targetGCho;
  final int targetGPro;
  final int targetGGra;
  final DateTime disclaimerAceptadoEn;

  const UserProfile({
    required this.sexo,
    required this.edad,
    required this.pesoKg,
    required this.alturaCm,
    required this.actividad,
    required this.objetivo,
    required this.tdeeKcal,
    required this.targetKcalDia,
    required this.targetGCho,
    required this.targetGPro,
    required this.targetGGra,
    required this.disclaimerAceptadoEn,
  });
}

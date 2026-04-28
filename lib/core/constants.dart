import '../domain/enums.dart';

// Harris-Benedict revisada (Roza-Shizgal 1984) — a verificar bibliográficamente.
double tmbHombre(double pesoKg, int alturaCm, int edad) =>
    88.362 + 13.397 * pesoKg + 4.799 * alturaCm - 5.677 * edad;

double tmbMujer(double pesoKg, int alturaCm, int edad) =>
    447.593 + 9.247 * pesoKg + 3.098 * alturaCm - 4.330 * edad;

const Map<Actividad, double> factoresActividad = {
  Actividad.sedentario: 1.2,
  Actividad.ligero: 1.375,
  Actividad.moderado: 1.55,
  Actividad.activo: 1.725,
  Actividad.muyActivo: 1.9,
};

const Map<Objetivo, int> ajusteObjetivoKcal = {
  Objetivo.perder: -500,
  Objetivo.mantener: 0,
  Objetivo.ganar: 300,
};

class SplitMacros {
  final double cho;
  final double pro;
  final double gra;
  const SplitMacros(this.cho, this.pro, this.gra);
}

const Map<Objetivo, SplitMacros> splitsMacros = {
  Objetivo.perder: SplitMacros(0.40, 0.30, 0.30),
  Objetivo.mantener: SplitMacros(0.50, 0.20, 0.30),
  Objetivo.ganar: SplitMacros(0.50, 0.25, 0.25),
};

class ReglaFrecuencia {
  final int min;
  final int max;
  const ReglaFrecuencia({required this.min, required this.max});
}

const Map<String, ReglaFrecuencia> reglasFrecuencia = {
  'pasta_no_integral': ReglaFrecuencia(min: 0, max: 1),
  'embutido_magro': ReglaFrecuencia(min: 0, max: 2),
  'pescado': ReglaFrecuencia(min: 3, max: 7),
  'legumbre': ReglaFrecuencia(min: 2, max: 7),
};

const double desviacionMaxKcal = 0.10;
const double desviacionMaxMacro = 0.10;

// Validaciones onboarding
const int edadMin = 18;
const int edadMax = 99;
const double pesoMinKg = 30.0;
const double pesoMaxKg = 250.0;
const int alturaMinCm = 120;
const int alturaMaxCm = 220;

// Schema versioning
const int currentSchemaVersion = 1;
const String prefsDisclaimerAceptado = 'disclaimer_aceptado';
const String prefsSchemaVersion = 'schema_version';

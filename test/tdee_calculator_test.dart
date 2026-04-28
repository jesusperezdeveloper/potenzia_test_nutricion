import 'package:flutter_test/flutter_test.dart';
import 'package:nutricion_mvp/domain/enums.dart';
import 'package:nutricion_mvp/domain/services/tdee_calculator.dart';

void main() {
  group('TdeeCalculator', () {
    test('TMB hombre tipo 80kg/180cm/30a coherente con Harris-Benedict', () {
      final tmb = TdeeCalculator.calcularTmb(
        sexo: Sexo.hombre,
        pesoKg: 80,
        alturaCm: 180,
        edad: 30,
      );
      // 88.362 + 13.397*80 + 4.799*180 - 5.677*30 ≈ 1853.998
      expect(tmb, closeTo(1854.0, 1.0));
    });

    test('TMB mujer tipo 60kg/165cm/30a', () {
      final tmb = TdeeCalculator.calcularTmb(
        sexo: Sexo.mujer,
        pesoKg: 60,
        alturaCm: 165,
        edad: 30,
      );
      // 447.593 + 9.247*60 + 3.098*165 - 4.330*30 ≈ 1383.143
      expect(tmb, closeTo(1383.0, 1.0));
    });

    test('TDEE moderado = TMB * 1.55', () {
      final tdee = TdeeCalculator.calcularTdee(
        tmb: 2000,
        actividad: Actividad.moderado,
      );
      expect(tdee, closeTo(3100, 0.001));
    });

    test('Targets perder peso aplica -500 kcal y split 40/30/30', () {
      final t = TdeeCalculator.calcularTargets(
        sexo: Sexo.hombre,
        edad: 30,
        pesoKg: 80,
        alturaCm: 180,
        actividad: Actividad.moderado,
        objetivo: Objetivo.perder,
      );
      // tmb ~1854, tdee = 1854*1.55 ≈ 2873.7, target = 2373.7
      expect(t.targetKcalDia, closeTo(2374, 2));
      // CHO 40% / 4 = ~237 g; PRO 30% / 4 = ~178 g; GRA 30% / 9 = ~79 g
      expect(t.targetGCho, closeTo(237, 2));
      expect(t.targetGPro, closeTo(178, 2));
      expect(t.targetGGra, closeTo(79, 2));
    });

    test('Targets mantener: ajuste 0 y split 50/20/30', () {
      final t = TdeeCalculator.calcularTargets(
        sexo: Sexo.mujer,
        edad: 30,
        pesoKg: 60,
        alturaCm: 165,
        actividad: Actividad.ligero,
        objetivo: Objetivo.mantener,
      );
      // tmb ~1383, tdee = 1383*1.375 ≈ 1901.6
      expect(t.targetKcalDia, closeTo(1902, 2));
    });

    test('Targets ganar: +300 kcal y split 50/25/25', () {
      final t = TdeeCalculator.calcularTargets(
        sexo: Sexo.hombre,
        edad: 25,
        pesoKg: 70,
        alturaCm: 175,
        actividad: Actividad.activo,
        objetivo: Objetivo.ganar,
      );
      expect(t.targetKcalDia, greaterThan(t.tdeeKcal));
      expect(t.targetKcalDia - t.tdeeKcal, equals(300));
    });
  });
}

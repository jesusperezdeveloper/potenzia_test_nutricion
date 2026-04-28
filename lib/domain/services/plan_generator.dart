import 'dart:math';

import '../../core/constants.dart';
import '../../core/result.dart';
import '../enums.dart';
import '../models/recipe.dart';
import '../models/user_profile.dart';
import '../models/weekly_plan.dart';

enum ErrorMotor { catalogoInsuficiente, sinSolucion }

class PlanGenerator {
  final Random _rng;
  PlanGenerator({Random? rng}) : _rng = rng ?? Random();

  Result<WeeklyPlan, ErrorMotor> generar({
    required UserProfile perfil,
    required List<Recipe> catalogo,
  }) {
    // Validación de catálogo mínimo: al menos 1 receta por hueco.
    for (final h in Hueco.values) {
      final candidatas = catalogo.where((r) => r.huecos.contains(h)).toList();
      if (candidatas.isEmpty) {
        return const Err(ErrorMotor.catalogoInsuficiente);
      }
    }

    // Reintentos completos con shuffles distintos.
    const maxIntentos = 25;
    for (var intento = 0; intento < maxIntentos; intento++) {
      final plan = _intentarGenerar(perfil, catalogo);
      if (plan != null) {
        return Ok(plan);
      }
    }
    return const Err(ErrorMotor.sinSolucion);
  }

  WeeklyPlan? _intentarGenerar(UserProfile perfil, List<Recipe> catalogo) {
    final dias = <DayPlan>[];
    final usadasSemana = <String, int>{}; // recipeId -> count
    final categoriasSemana = <String, int>{}; // categoria -> count

    final orderHuecos = Hueco.values;

    for (final dia in DiaSemana.values) {
      final ingestasDia = <Hueco, String>{};
      double kcalDia = 0, choDia = 0, proDia = 0, graDia = 0;

      for (final hueco in orderHuecos) {
        final candidatas =
            catalogo.where((r) => r.huecos.contains(hueco)).toList();
        // Filtrar por reglas duras de frecuencia (max).
        final filtradas = candidatas.where((r) {
          for (final cat in r.categorias) {
            final regla = reglasFrecuencia[cat];
            if (regla == null) continue;
            final actual = categoriasSemana[cat] ?? 0;
            if (actual >= regla.max) return false;
          }
          return true;
        }).toList();
        final pool = filtradas.isNotEmpty ? filtradas : candidatas;

        // Penalizar repeticiones de la misma receta en la semana.
        pool.sort((a, b) {
          final ua = usadasSemana[a.id] ?? 0;
          final ub = usadasSemana[b.id] ?? 0;
          if (ua != ub) return ua - ub;
          return _rng.nextInt(3) - 1;
        });

        // Coger top-K menos usadas y elegir la que mejor encaja con kcal/macros.
        final topK = pool.take(min(8, pool.length)).toList()..shuffle(_rng);

        Recipe? mejor;
        double mejorScore = double.infinity;
        for (final r in topK) {
          final score = _scoreEncaje(
            kcalActual: kcalDia,
            choActual: choDia,
            proActual: proDia,
            graActual: graDia,
            candidata: r,
            perfil: perfil,
            huecosRestantesSinContarActual:
                _huecosRestantes(orderHuecos, hueco) - 1,
          );
          if (score < mejorScore) {
            mejorScore = score;
            mejor = r;
          }
        }

        mejor ??= pool.first;
        ingestasDia[hueco] = mejor.id;
        kcalDia += mejor.kcal;
        choDia += mejor.gCho;
        proDia += mejor.gPro;
        graDia += mejor.gGra;
        usadasSemana[mejor.id] = (usadasSemana[mejor.id] ?? 0) + 1;
        for (final cat in mejor.categorias) {
          categoriasSemana[cat] = (categoriasSemana[cat] ?? 0) + 1;
        }
      }

      dias.add(DayPlan(
        dia: dia,
        ingestas: ingestasDia,
        kcalTotales: kcalDia,
        gChoTotales: choDia,
        gProTotales: proDia,
        gGraTotales: graDia,
      ));
    }

    // Pasada de swap para cumplir mínimos semanales (pescado ≥3, legumbre ≥2).
    _swapParaMinimos(dias, catalogo, categoriasSemana, usadasSemana);

    // Recalcular totales tras swaps (por si cambiaron recetas).
    final diasFinales = dias.map((d) {
      double k = 0, c = 0, p = 0, g = 0;
      for (final id in d.ingestas.values) {
        final r = catalogo.firstWhere((x) => x.id == id);
        k += r.kcal;
        c += r.gCho;
        p += r.gPro;
        g += r.gGra;
      }
      return DayPlan(
        dia: d.dia,
        ingestas: d.ingestas,
        kcalTotales: k,
        gChoTotales: c,
        gProTotales: p,
        gGraTotales: g,
      );
    }).toList();

    // Verificar mínimos. Si falla, intento descartado.
    final totalesCat = <String, int>{};
    for (final d in diasFinales) {
      for (final id in d.ingestas.values) {
        final r = catalogo.firstWhere((x) => x.id == id);
        for (final cat in r.categorias) {
          totalesCat[cat] = (totalesCat[cat] ?? 0) + 1;
        }
      }
    }
    for (final entry in reglasFrecuencia.entries) {
      final n = totalesCat[entry.key] ?? 0;
      if (n < entry.value.min) return null;
    }

    // (Soft) verificar verdura ≥1/día en comida o cena.
    for (final d in diasFinales) {
      final tieneVerdura = [Hueco.comida, Hueco.cena].any((h) {
        final id = d.ingestas[h];
        if (id == null) return false;
        final r = catalogo.firstWhere((x) => x.id == id);
        return r.categorias.contains('verdura');
      });
      if (!tieneVerdura) return null;
    }

    return WeeklyPlan(
      generadoEn: DateTime.now(),
      targetKcalDia: perfil.targetKcalDia,
      targetGCho: perfil.targetGCho,
      targetGPro: perfil.targetGPro,
      targetGGra: perfil.targetGGra,
      dias: diasFinales,
    );
  }

  int _huecosRestantes(List<Hueco> orden, Hueco actual) {
    final idx = orden.indexOf(actual);
    return orden.length - idx;
  }

  double _scoreEncaje({
    required double kcalActual,
    required double choActual,
    required double proActual,
    required double graActual,
    required Recipe candidata,
    required UserProfile perfil,
    required int huecosRestantesSinContarActual,
  }) {
    // Estimación: tras esta receta quedan N huecos. Asignamos parte proporcional
    // del target restante para ver si esta receta deja un día viable.
    final targetK = perfil.targetKcalDia.toDouble();
    final targetC = perfil.targetGCho.toDouble();
    final targetP = perfil.targetGPro.toDouble();
    final targetG = perfil.targetGGra.toDouble();

    final kTras = kcalActual + candidata.kcal;
    final cTras = choActual + candidata.gCho;
    final pTras = proActual + candidata.gPro;
    final gTras = graActual + candidata.gGra;

    // Penalización principal: distancia al objetivo proporcional a huecos consumidos.
    final fraccionConsumida = 1 -
        (huecosRestantesSinContarActual / Hueco.values.length);
    final dK = (kTras - targetK * fraccionConsumida).abs() / targetK;
    final dC = (cTras - targetC * fraccionConsumida).abs() / targetC;
    final dP = (pTras - targetP * fraccionConsumida).abs() / targetP;
    final dG = (gTras - targetG * fraccionConsumida).abs() / targetG;

    return dK * 2.0 + dC + dP + dG;
  }

  void _swapParaMinimos(
    List<DayPlan> dias,
    List<Recipe> catalogo,
    Map<String, int> categoriasSemana,
    Map<String, int> usadasSemana,
  ) {
    for (final entry in reglasFrecuencia.entries) {
      final cat = entry.key;
      final min = entry.value.min;
      var actual = categoriasSemana[cat] ?? 0;
      if (actual >= min) continue;
      // Intentar swaps hasta cubrir el mínimo.
      var seguridad = 0;
      while (actual < min && seguridad < 50) {
        seguridad++;
        final swapped =
            _intentarSwap(dias, catalogo, cat, categoriasSemana, usadasSemana);
        if (!swapped) break;
        actual = categoriasSemana[cat] ?? 0;
      }
    }
  }

  bool _intentarSwap(
    List<DayPlan> dias,
    List<Recipe> catalogo,
    String catNecesaria,
    Map<String, int> categoriasSemana,
    Map<String, int> usadasSemana,
  ) {
    // Buscar una receta del catálogo con esa categoría que encaje en algún hueco.
    final candidatas = catalogo.where((r) => r.categorias.contains(catNecesaria));
    for (final cand in candidatas) {
      for (var dIdx = 0; dIdx < dias.length; dIdx++) {
        final d = dias[dIdx];
        for (final hueco in cand.huecos) {
          final actualId = d.ingestas[hueco];
          if (actualId == null) continue;
          final actual = catalogo.firstWhere((r) => r.id == actualId);
          if (actual.id == cand.id) continue;
          // Verificar que el swap no rompe ningún max.
          var ok = true;
          for (final c in cand.categorias) {
            final regla = reglasFrecuencia[c];
            if (regla == null) continue;
            final delta = actual.categorias.contains(c) ? 0 : 1;
            if ((categoriasSemana[c] ?? 0) + delta > regla.max) {
              ok = false;
              break;
            }
          }
          if (!ok) continue;
          // Aplicar swap.
          final nuevasIngestas = Map<Hueco, String>.from(d.ingestas);
          nuevasIngestas[hueco] = cand.id;
          dias[dIdx] = DayPlan(
            dia: d.dia,
            ingestas: nuevasIngestas,
            kcalTotales: d.kcalTotales,
            gChoTotales: d.gChoTotales,
            gProTotales: d.gProTotales,
            gGraTotales: d.gGraTotales,
          );
          // Actualizar contadores.
          for (final c in actual.categorias) {
            categoriasSemana[c] = (categoriasSemana[c] ?? 0) - 1;
          }
          for (final c in cand.categorias) {
            categoriasSemana[c] = (categoriasSemana[c] ?? 0) + 1;
          }
          usadasSemana[actual.id] = (usadasSemana[actual.id] ?? 0) - 1;
          usadasSemana[cand.id] = (usadasSemana[cand.id] ?? 0) + 1;
          return true;
        }
      }
    }
    return false;
  }
}

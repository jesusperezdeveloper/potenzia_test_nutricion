import '../enums.dart';

class DayPlan {
  final DiaSemana dia;
  final Map<Hueco, String> ingestas; // hueco -> recipeId
  final double kcalTotales;
  final double gChoTotales;
  final double gProTotales;
  final double gGraTotales;

  const DayPlan({
    required this.dia,
    required this.ingestas,
    required this.kcalTotales,
    required this.gChoTotales,
    required this.gProTotales,
    required this.gGraTotales,
  });

  Map<String, dynamic> toJson() => {
        'dia': dia.name,
        'ingestas': {
          for (final e in ingestas.entries) e.key.key: e.value,
        },
        'kcal': kcalTotales,
        'cho': gChoTotales,
        'pro': gProTotales,
        'gra': gGraTotales,
      };

  static DayPlan fromJson(Map<String, dynamic> json) {
    final ingestas = <Hueco, String>{};
    final raw = json['ingestas'] as Map<String, dynamic>;
    raw.forEach((k, v) => ingestas[HuecoLabel.fromKey(k)] = v as String);
    return DayPlan(
      dia: DiaSemana.values.firstWhere((d) => d.name == json['dia']),
      ingestas: ingestas,
      kcalTotales: (json['kcal'] as num).toDouble(),
      gChoTotales: (json['cho'] as num).toDouble(),
      gProTotales: (json['pro'] as num).toDouble(),
      gGraTotales: (json['gra'] as num).toDouble(),
    );
  }
}

class WeeklyPlan {
  final DateTime generadoEn;
  final int targetKcalDia;
  final int targetGCho;
  final int targetGPro;
  final int targetGGra;
  final List<DayPlan> dias;

  const WeeklyPlan({
    required this.generadoEn,
    required this.targetKcalDia,
    required this.targetGCho,
    required this.targetGPro,
    required this.targetGGra,
    required this.dias,
  });

  Map<String, dynamic> toJson() => {
        'generado_en': generadoEn.toIso8601String(),
        'target_kcal': targetKcalDia,
        'target_cho': targetGCho,
        'target_pro': targetGPro,
        'target_gra': targetGGra,
        'dias': dias.map((d) => d.toJson()).toList(),
      };

  static WeeklyPlan fromJson(Map<String, dynamic> json) => WeeklyPlan(
        generadoEn: DateTime.parse(json['generado_en'] as String),
        targetKcalDia: json['target_kcal'] as int,
        targetGCho: json['target_cho'] as int,
        targetGPro: json['target_pro'] as int,
        targetGGra: json['target_gra'] as int,
        dias: (json['dias'] as List)
            .map((d) => DayPlan.fromJson(d as Map<String, dynamic>))
            .toList(),
      );
}

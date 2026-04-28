import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/enums.dart';
import '../../../domain/models/recipe.dart';
import '../../../domain/models/user_profile.dart';
import '../../../domain/models/weekly_plan.dart';

class DayCard extends StatelessWidget {
  final DayPlan day;
  final UserProfile perfil;
  final Map<String, Recipe> recetasById;
  const DayCard({
    super.key,
    required this.day,
    required this.perfil,
    required this.recetasById,
  });

  String _porcentaje(double actual, int target) {
    if (target == 0) return '0%';
    final pct = ((actual - target) / target) * 100;
    final sign = pct >= 0 ? '+' : '';
    return '$sign${pct.toStringAsFixed(1)}%';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(day.dia.label,
                    style: Theme.of(context).textTheme.titleMedium),
                Text(
                  '${day.kcalTotales.round()} kcal · ${_porcentaje(day.kcalTotales, perfil.targetKcalDia)}',
                  style: TextStyle(
                      color: cs.onSurfaceVariant, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'CHO ${day.gChoTotales.round()} g · PRO ${day.gProTotales.round()} g · GRA ${day.gGraTotales.round()} g',
              style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
            ),
            const Divider(height: 18),
            ...Hueco.values.map((h) {
              final id = day.ingestas[h];
              final r = id != null ? recetasById[id] : null;
              return InkWell(
                onTap: r == null ? null : () => context.push('/recipe/${r.id}'),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 96,
                        child: Text(
                          h.label,
                          style: TextStyle(
                              color: cs.onSurfaceVariant, fontSize: 13),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          r?.nombre ?? '—',
                          style: const TextStyle(fontSize: 14.5),
                        ),
                      ),
                      Text(
                        r != null ? '${r.kcal.round()} kcal' : '',
                        style: TextStyle(
                            color: cs.onSurfaceVariant, fontSize: 12.5),
                      ),
                      const SizedBox(width: 6),
                      Icon(Icons.chevron_right,
                          size: 18, color: cs.onSurfaceVariant),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

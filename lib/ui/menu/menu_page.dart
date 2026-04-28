import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../domain/services/plan_generator.dart';
import 'widgets/day_card.dart';

class MenuPage extends ConsumerWidget {
  const MenuPage({super.key});

  Future<void> _regenerar(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Regenerar semana'),
        content: const Text(
          'Se sustituirá tu plan actual por uno nuevo. ¿Continuar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Regenerar'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    final perfil = await ref.read(perfilProvider.future);
    if (perfil == null) return;
    final catalogo = await ref.read(catalogoProvider.future);
    final res = ref
        .read(planGeneratorProvider)
        .generar(perfil: perfil, catalogo: catalogo);
    if (res.isOk) {
      await ref.read(planRepoProvider).save(res.valueOrNull!);
      ref.invalidate(planProvider);
    } else {
      if (context.mounted) {
        final msg = res.errorOrNull == ErrorMotor.catalogoInsuficiente
            ? 'Catálogo insuficiente.'
            : 'No se pudo generar un plan. Tu plan anterior se mantiene.';
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(msg)));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfilAsync = ref.watch(perfilProvider);
    final planAsync = ref.watch(planProvider);
    final catalogoAsync = ref.watch(catalogoProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tu menú semanal'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Regenerar semana',
            onPressed: () => _regenerar(context, ref),
          ),
        ],
      ),
      body: SafeArea(
        child: perfilAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (perfil) {
            if (perfil == null) {
              return const Center(child: Text('Perfil no encontrado.'));
            }
            return planAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (plan) {
                if (plan == null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'No hay plan generado.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                        FilledButton(
                          onPressed: () => _regenerar(context, ref),
                          child: const Text('Generar ahora'),
                        ),
                      ],
                    ),
                  );
                }
                return catalogoAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('Error: $e')),
                  data: (catalogo) {
                    final byId = {for (final r in catalogo) r.id: r};
                    return ListView(
                      padding: const EdgeInsets.only(top: 8, bottom: 80),
                      children: [
                        _MiObjetivoCard(perfil: perfil),
                        ...plan.dias.map((d) => DayCard(
                              day: d,
                              perfil: perfil,
                              recetasById: byId,
                            )),
                        const Padding(
                          padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
                          child: Text(
                            'Macros calculados sobre CIQUAL 2025 — ANSES.',
                            style:
                                TextStyle(fontSize: 11.5, color: Colors.grey),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _MiObjetivoCard extends StatelessWidget {
  final dynamic perfil;
  const _MiObjetivoCard({required this.perfil});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      color: cs.primaryContainer.withValues(alpha: 0.35),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Mi objetivo',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              '${perfil.targetKcalDia} kcal/día · TDEE ${perfil.tdeeKcal} kcal',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              'Objetivo: ${perfil.targetGCho} g CHO · ${perfil.targetGPro} g PRO · ${perfil.targetGGra} g GRA',
              style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

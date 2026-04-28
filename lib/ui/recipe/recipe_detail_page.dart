import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../domain/enums.dart';

class RecipeDetailPage extends ConsumerWidget {
  final String recipeId;
  const RecipeDetailPage({super.key, required this.recipeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogoAsync = ref.watch(catalogoProvider);
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de receta')),
      body: SafeArea(
        child: catalogoAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (catalogo) {
            final r = catalogo.where((x) => x.id == recipeId).firstOrNull;
            if (r == null) {
              return const Center(child: Text('Receta no encontrada'));
            }
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(r.nombre,
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 6),
                Text(
                  'Compatible con: ${r.huecos.map((h) => h.label).join(", ")}',
                  style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _MacroBox(label: 'kcal', value: r.kcal.round().toString()),
                        _MacroBox(label: 'CHO', value: '${r.gCho.round()} g'),
                        _MacroBox(label: 'PRO', value: '${r.gPro.round()} g'),
                        _MacroBox(label: 'GRA', value: '${r.gGra.round()} g'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text('Ingredientes',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                ...r.ingredientes.map(
                  (i) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ', style: TextStyle(fontSize: 14)),
                        Expanded(
                          child: Text(
                            '${i.label} (${i.cantidadG.round()} g) — ${i.nombre}',
                            style: const TextStyle(fontSize: 14, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text('Preparación',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                ...r.pasos.asMap().entries.map(
                      (e) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 24,
                              child: Text('${e.key + 1}.',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14)),
                            ),
                            Expanded(
                              child: Text(e.value,
                                  style: const TextStyle(
                                      fontSize: 14.5, height: 1.45)),
                            ),
                          ],
                        ),
                      ),
                    ),
                const SizedBox(height: 24),
                Text(
                  'Macros calculados sobre ${r.fuenteMacros}.',
                  style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MacroBox extends StatelessWidget {
  final String label;
  final String value;
  const _MacroBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(label,
            style: TextStyle(
                fontSize: 11,
                color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ],
    );
  }
}

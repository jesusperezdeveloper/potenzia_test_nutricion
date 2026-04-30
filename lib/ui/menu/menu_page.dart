import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../domain/enums.dart';
import '../../domain/models/recipe.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/models/weekly_plan.dart';
import '../../domain/services/plan_generator.dart';

class MenuPage extends ConsumerStatefulWidget {
  const MenuPage({super.key});

  @override
  ConsumerState<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends ConsumerState<MenuPage> {
  int _selectedDayIndex = _todayIndex();

  static int _todayIndex() {
    // DateTime.weekday: lunes=1 ... domingo=7  →  0..6
    return DateTime.now().weekday - 1;
  }

  Future<void> _regenerar() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Regenerar semana'),
        content:
            const Text('Se sustituirá tu plan actual por uno nuevo. ¿Continuar?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Regenerar')),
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
    } else if (mounted) {
      final msg = res.errorOrNull == ErrorMotor.catalogoInsuficiente
          ? 'Catálogo insuficiente.'
          : 'No se pudo generar un plan. Tu plan anterior se mantiene.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final perfilAsync = ref.watch(perfilProvider);
    final planAsync = ref.watch(planProvider);
    final catalogoAsync = ref.watch(catalogoProvider);

    return Scaffold(
      bottomNavigationBar: const _BottomNav(currentIndex: 0),
      body: SafeArea(
        bottom: false,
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
                if (plan == null) return _EmptyPlan(onGenerar: _regenerar);
                return catalogoAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('Error: $e')),
                  data: (catalogo) => _MenuContent(
                    perfil: perfil,
                    plan: plan,
                    catalogo: catalogo,
                    selectedDayIndex: _selectedDayIndex,
                    onSelectDay: (i) => setState(() => _selectedDayIndex = i),
                    onRegenerar: _regenerar,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _MenuContent extends StatelessWidget {
  final UserProfile perfil;
  final WeeklyPlan plan;
  final List<Recipe> catalogo;
  final int selectedDayIndex;
  final ValueChanged<int> onSelectDay;
  final VoidCallback onRegenerar;

  const _MenuContent({
    required this.perfil,
    required this.plan,
    required this.catalogo,
    required this.selectedDayIndex,
    required this.onSelectDay,
    required this.onRegenerar,
  });

  @override
  Widget build(BuildContext context) {
    final byId = {for (final r in catalogo) r.id: r};
    final day = plan.dias.length > selectedDayIndex
        ? plan.dias[selectedDayIndex]
        : plan.dias.first;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        _TopBar(
          greeting: 'Tu menú',
          onSettings: onRegenerar,
        ),
        const SizedBox(height: 16),
        _TargetCard(perfil: perfil),
        const SizedBox(height: 20),
        _DaySelector(
          dias: plan.dias,
          selectedIndex: selectedDayIndex,
          onSelect: onSelectDay,
        ),
        const SizedBox(height: 24),
        const Text(
          'Menú del día',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        ...Hueco.values.map((h) {
          final id = day.ingestas[h];
          final r = id != null ? byId[id] : null;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _MealCard(hueco: h, recipe: r),
          );
        }),
        const SizedBox(height: 12),
        const Text(
          'Macros calculados sobre CIQUAL 2025 — ANSES.',
          style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
        ),
      ],
    );
  }

}

class _TopBar extends StatelessWidget {
  final String greeting;
  final VoidCallback onSettings;
  const _TopBar({required this.greeting, required this.onSettings});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            greeting,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.refresh, color: AppColors.textPrimary),
          tooltip: 'Regenerar semana',
          onPressed: onSettings,
        ),
      ],
    );
  }
}

class _TargetCard extends StatelessWidget {
  final UserProfile perfil;
  const _TargetCard({required this.perfil});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tu objetivo de hoy',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '${perfil.targetKcalDia}',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                    letterSpacing: -0.5,
                  ),
                ),
                const TextSpan(
                  text: ' kcal',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accent,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _MacroChip(label: 'Proteínas', value: '${perfil.targetGPro} g'),
              _MacroChip(
                  label: 'Carbohidratos', value: '${perfil.targetGCho} g'),
              _MacroChip(label: 'Grasas', value: '${perfil.targetGGra} g'),
            ],
          ),
        ],
      ),
    );
  }
}

class _MacroChip extends StatelessWidget {
  final String label;
  final String value;
  const _MacroChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.chipSoft,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Text(
        '$label $value',
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _DaySelector extends StatelessWidget {
  final List<DayPlan> dias;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  const _DaySelector({
    required this.dias,
    required this.selectedIndex,
    required this.onSelect,
  });

  static const _abbr = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(dias.length, (i) {
          final selected = i == selectedIndex;
          // Mostrar el día del mes alineado al selector usando el offset desde
          // el lunes de esta semana, no el día actual.
          final monday = today.subtract(Duration(days: today.weekday - 1));
          final dayDate = monday.add(Duration(days: i));
          return Padding(
            padding: EdgeInsets.only(right: i == dias.length - 1 ? 0 : 8),
            child: _DayPill(
              abbr: _abbr[i],
              dayNumber: dayDate.day,
              selected: selected,
              onTap: () => onSelect(i),
            ),
          );
        }),
      ),
    );
  }
}

class _DayPill extends StatelessWidget {
  final String abbr;
  final int dayNumber;
  final bool selected;
  final VoidCallback onTap;
  const _DayPill({
    required this.abbr,
    required this.dayNumber,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.chip),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 56,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
        child: Column(
          children: [
            Text(
              abbr,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: selected ? Colors.white : AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$dayNumber',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MealCard extends StatelessWidget {
  final Hueco hueco;
  final Recipe? recipe;
  const _MealCard({required this.hueco, required this.recipe});

  @override
  Widget build(BuildContext context) {
    final r = recipe;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.card),
      onTap: r == null ? null : () => context.push('/recipe/${r.id}'),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Row(
          children: [
            _MealThumb(hueco: hueco),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hueco.label.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.1,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    r?.nombre ?? 'Sin asignar',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (r != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      '${r.kcal.round()} kcal',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accent,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

class _MealThumb extends StatelessWidget {
  final Hueco hueco;
  const _MealThumb({required this.hueco});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: AppColors.chipSoft,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Icon(_iconFor(hueco), color: AppColors.primary, size: 28),
    );
  }

  IconData _iconFor(Hueco h) {
    switch (h) {
      case Hueco.desayuno:
        return Icons.coffee;
      case Hueco.mediaManana:
        return Icons.local_cafe_outlined;
      case Hueco.comida:
        return Icons.restaurant;
      case Hueco.merienda:
        return Icons.cookie_outlined;
      case Hueco.cena:
        return Icons.dinner_dining;
    }
  }
}

class _BottomNav extends StatelessWidget {
  final int currentIndex;
  const _BottomNav({required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                  icon: Icons.restaurant_menu,
                  label: 'Menú',
                  selected: currentIndex == 0),
              _NavItem(
                  icon: Icons.menu_book_outlined,
                  label: 'Recetas',
                  selected: currentIndex == 1),
              _NavItem(
                  icon: Icons.person_outline,
                  label: 'Perfil',
                  selected: currentIndex == 2),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textMuted;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _EmptyPlan extends StatelessWidget {
  final VoidCallback onGenerar;
  const _EmptyPlan({required this.onGenerar});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.eco, size: 64, color: AppColors.primary),
            const SizedBox(height: 16),
            const Text(
              'Aún no hay plan generado.',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onGenerar,
              child: const Text('GENERAR AHORA'),
            ),
          ],
        ),
      ),
    );
  }
}

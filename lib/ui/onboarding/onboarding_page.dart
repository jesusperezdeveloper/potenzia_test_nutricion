import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../domain/enums.dart';
import '../../domain/services/plan_generator.dart';
import 'onboarding_controller.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _pageController = PageController();
  int _step = 0;
  static const _totalSteps = 6;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_step < _totalSteps - 1) {
      setState(() => _step++);
      _pageController.animateToPage(
        _step,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    } else {
      _finalizar();
    }
  }

  void _back() {
    if (_step == 0) return;
    setState(() => _step--);
    _pageController.animateToPage(
      _step,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  Future<void> _finalizar() async {
    final state = ref.read(onboardingProvider);
    final perfil = state.toProfile();
    if (perfil == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    await ref.read(profileRepoProvider).save(perfil);
    final catalogo = await ref.read(recipeRepoProvider).getAll();
    final res = ref
        .read(planGeneratorProvider)
        .generar(perfil: perfil, catalogo: catalogo);
    if (res.isOk) {
      await ref.read(planRepoProvider).save(res.valueOrNull!);
    }

    ref.invalidate(perfilProvider);
    ref.invalidate(planProvider);

    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop();

    if (res.isErr) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_errorMsg(res.errorOrNull!))),
      );
      return;
    }
    if (mounted) context.go('/menu');
  }

  String _errorMsg(ErrorMotor e) {
    switch (e) {
      case ErrorMotor.catalogoInsuficiente:
        return 'Catálogo insuficiente para generar el plan.';
      case ErrorMotor.sinSolucion:
        return 'No se ha podido generar un plan que cumpla las restricciones. '
            'Inténtalo de nuevo.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingProvider);
    final canGoNext = state.stepValido(_step);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _OnboardingHeader(
              step: _step,
              totalSteps: _totalSteps,
              onBack: _step == 0 ? null : _back,
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: const [
                  _StepSexo(),
                  _StepEdad(),
                  _StepPeso(),
                  _StepAltura(),
                  _StepActividad(),
                  _StepObjetivo(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: FilledButton(
                onPressed: canGoNext ? _next : null,
                child: Text(
                  _step == _totalSteps - 1
                      ? 'CALCULAR MI PLAN'
                      : 'CONTINUAR',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingHeader extends StatelessWidget {
  final int step;
  final int totalSteps;
  final VoidCallback? onBack;
  const _OnboardingHeader({
    required this.step,
    required this.totalSteps,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 20, 8),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 48,
                height: 48,
                child: onBack == null
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.arrow_back,
                            color: AppColors.textPrimary),
                        onPressed: onBack,
                      ),
              ),
              const Spacer(),
              Text(
                'Paso ${step + 1} de $totalSteps',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: _ProgressSegments(step: step, total: totalSteps),
          ),
        ],
      ),
    );
  }
}

class _ProgressSegments extends StatelessWidget {
  final int step;
  final int total;
  const _ProgressSegments({required this.step, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(total, (i) {
        final filled = i <= step;
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: i == total - 1 ? 0 : 6),
            height: 6,
            decoration: BoxDecoration(
              color: filled ? AppColors.primary : AppColors.border,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
          ),
        );
      }),
    );
  }
}

// =================== STEPS ===================

abstract class _StepBase extends ConsumerWidget {
  const _StepBase();
  String get titulo;
  String? get subtitulo => null;

  Widget contenido(BuildContext context, WidgetRef ref);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: Theme.of(context).textTheme.headlineLarge),
          if (subtitulo != null) ...[
            const SizedBox(height: 8),
            Text(
              subtitulo!,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                color: AppColors.textMuted,
              ),
            ),
          ],
          const SizedBox(height: 24),
          contenido(context, ref),
        ],
      ),
    );
  }
}

class _StepSexo extends _StepBase {
  const _StepSexo();
  @override
  String get titulo => 'Sexo biológico';
  @override
  String? get subtitulo => 'Necesario para calcular tu metabolismo basal.';

  @override
  Widget contenido(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingProvider);
    return Column(
      children: Sexo.values.map((s) {
        final selected = state.sexo == s;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _OptionCard(
            icon: s == Sexo.hombre ? Icons.male : Icons.female,
            title: s.label,
            selected: selected,
            onTap: () => ref.read(onboardingProvider.notifier).setSexo(s),
          ),
        );
      }).toList(),
    );
  }
}

class _StepEdad extends _StepBase {
  const _StepEdad();
  @override
  String get titulo => '¿Cuántos años tienes?';
  @override
  String? get subtitulo => 'Entre $edadMin y $edadMax años.';

  @override
  Widget contenido(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingProvider);
    return TextFormField(
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      initialValue: state.edad?.toString(),
      decoration: InputDecoration(
        labelText: 'Edad',
        suffixText: 'años',
        errorText:
            state.edad != null && (state.edad! < edadMin || state.edad! > edadMax)
                ? 'Debe estar entre $edadMin y $edadMax'
                : null,
      ),
      onChanged: (v) {
        final n = int.tryParse(v);
        ref.read(onboardingProvider.notifier).setEdad(n);
      },
    );
  }
}

class _StepPeso extends _StepBase {
  const _StepPeso();
  @override
  String get titulo => '¿Cuánto pesas?';
  @override
  String? get subtitulo => 'En kilogramos. Permite un decimal.';

  @override
  Widget contenido(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingProvider);
    return TextFormField(
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d{0,3}([.,]\d?)?$')),
      ],
      initialValue: state.pesoKg?.toString().replaceAll('.', ','),
      decoration: InputDecoration(
        labelText: 'Peso',
        suffixText: 'kg',
        errorText: state.pesoKg != null &&
                (state.pesoKg! < pesoMinKg || state.pesoKg! > pesoMaxKg)
            ? 'Debe estar entre ${pesoMinKg.toStringAsFixed(0)} y ${pesoMaxKg.toStringAsFixed(0)} kg'
            : null,
      ),
      onChanged: (v) {
        final n = double.tryParse(v.replaceAll(',', '.'));
        ref.read(onboardingProvider.notifier).setPeso(n);
      },
    );
  }
}

class _StepAltura extends _StepBase {
  const _StepAltura();
  @override
  String get titulo => '¿Cuánto mides?';
  @override
  String? get subtitulo => 'En centímetros.';

  @override
  Widget contenido(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingProvider);
    return TextFormField(
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      initialValue: state.alturaCm?.toString(),
      decoration: InputDecoration(
        labelText: 'Altura',
        suffixText: 'cm',
        errorText: state.alturaCm != null &&
                (state.alturaCm! < alturaMinCm || state.alturaCm! > alturaMaxCm)
            ? 'Debe estar entre $alturaMinCm y $alturaMaxCm cm'
            : null,
      ),
      onChanged: (v) {
        final n = int.tryParse(v);
        ref.read(onboardingProvider.notifier).setAltura(n);
      },
    );
  }
}

class _StepActividad extends _StepBase {
  const _StepActividad();
  @override
  String get titulo => 'Tu nivel de actividad';
  @override
  String? get subtitulo => 'Tu día a día, no solo el ejercicio.';

  @override
  Widget contenido(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingProvider);
    return Column(
      children: Actividad.values.map((a) {
        final selected = state.actividad == a;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _OptionCard(
            icon: _activityIcon(a),
            title: a.label,
            subtitle: a.descripcion,
            selected: selected,
            onTap: () => ref.read(onboardingProvider.notifier).setActividad(a),
          ),
        );
      }).toList(),
    );
  }

  IconData _activityIcon(Actividad a) {
    switch (a) {
      case Actividad.sedentario:
        return Icons.weekend_outlined;
      case Actividad.ligero:
        return Icons.directions_walk;
      case Actividad.moderado:
        return Icons.directions_bike;
      case Actividad.activo:
        return Icons.directions_run;
      case Actividad.muyActivo:
        return Icons.fitness_center;
    }
  }
}

class _StepObjetivo extends _StepBase {
  const _StepObjetivo();
  @override
  String get titulo => '¿Cuál es tu objetivo?';
  @override
  String? get subtitulo => 'Elige uno. Define las kcal diarias y los macros.';

  @override
  Widget contenido(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingProvider);
    return Column(
      children: Objetivo.values.map((o) {
        final selected = state.objetivo == o;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _OptionCard(
            icon: _goalIcon(o),
            title: o.label,
            subtitle: _goalSubtitle(o),
            selected: selected,
            onTap: () => ref.read(onboardingProvider.notifier).setObjetivo(o),
          ),
        );
      }).toList(),
    );
  }

  IconData _goalIcon(Objetivo o) {
    switch (o) {
      case Objetivo.perder:
        return Icons.trending_down;
      case Objetivo.mantener:
        return Icons.trending_flat;
      case Objetivo.ganar:
        return Icons.trending_up;
    }
  }

  String _goalSubtitle(Objetivo o) {
    switch (o) {
      case Objetivo.perder:
        return 'Déficit calórico controlado';
      case Objetivo.mantener:
        return 'Equilibrio entre ingesta y gasto';
      case Objetivo.ganar:
        return 'Superávit calórico moderado';
    }
  }
}

class _OptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;
  const _OptionCard({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.card),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        decoration: BoxDecoration(
          color: selected ? AppColors.chipSoft : Colors.white,
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.chipSoft,
              ),
              child: Icon(icon, color: AppColors.primary, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            _RadioIndicator(selected: selected),
          ],
        ),
      ),
    );
  }
}

class _RadioIndicator extends StatelessWidget {
  final bool selected;
  const _RadioIndicator({required this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.border,
          width: 2,
        ),
      ),
      child: selected
          ? Center(
              child: Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary,
                ),
              ),
            )
          : null,
    );
  }
}

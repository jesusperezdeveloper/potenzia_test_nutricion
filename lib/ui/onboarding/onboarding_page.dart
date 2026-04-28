import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants.dart';
import '../../core/providers.dart';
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
      appBar: AppBar(
        title: const Text('Configura tu perfil'),
        leading: _step == 0
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _back,
              ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: (_step + 1) / _totalSteps,
            minHeight: 4,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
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
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: FilledButton(
                onPressed: canGoNext ? _next : null,
                child: Text(_step == _totalSteps - 1 ? 'Finalizar' : 'Siguiente'),
              ),
            ),
          ],
        ),
      ),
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
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: Theme.of(context).textTheme.headlineSmall),
          if (subtitulo != null) ...[
            const SizedBox(height: 8),
            Text(subtitulo!,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant)),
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
          child: _OptionTile(
            label: s.label,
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
  String get titulo => 'Edad';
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
        labelText: 'Edad (años)',
        suffixText: 'años',
        errorText: state.edad != null && (state.edad! < edadMin || state.edad! > edadMax)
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
  String get titulo => 'Peso';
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
        labelText: 'Peso (kg)',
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
  String get titulo => 'Altura';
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
        labelText: 'Altura (cm)',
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
  String get titulo => 'Nivel de actividad';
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
          child: _OptionTile(
            label: a.label,
            subtitle: a.descripcion,
            selected: selected,
            onTap: () => ref.read(onboardingProvider.notifier).setActividad(a),
          ),
        );
      }).toList(),
    );
  }
}

class _StepObjetivo extends _StepBase {
  const _StepObjetivo();
  @override
  String get titulo => '¿Cuál es tu objetivo?';
  @override
  String? get subtitulo =>
      'Ajustaremos las calorías diarias y el reparto de macros.';

  @override
  Widget contenido(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingProvider);
    return Column(
      children: Objetivo.values.map((o) {
        final selected = state.objetivo == o;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _OptionTile(
            label: o.label,
            selected: selected,
            onTap: () => ref.read(onboardingProvider.notifier).setObjetivo(o),
          ),
        );
      }).toList(),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String label;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;
  const _OptionTile({
    required this.label,
    this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: selected ? cs.primaryContainer.withValues(alpha: 0.4) : Colors.white,
          border: Border.all(
            color: selected ? cs.primary : cs.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!,
                        style: TextStyle(
                            fontSize: 13, color: cs.onSurfaceVariant)),
                  ],
                ],
              ),
            ),
            if (selected) Icon(Icons.check_circle, color: cs.primary),
          ],
        ),
      ),
    );
  }
}

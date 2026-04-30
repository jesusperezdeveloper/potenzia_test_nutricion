import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/theme.dart';

class DisclaimerPage extends ConsumerStatefulWidget {
  const DisclaimerPage({super.key});

  @override
  ConsumerState<DisclaimerPage> createState() => _DisclaimerPageState();
}

class _DisclaimerPageState extends ConsumerState<DisclaimerPage> {
  bool _aceptado = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            children: [
              const _Wordmark(),
              const SizedBox(height: 24),
              const Expanded(child: _Hero()),
              Text(
                'Antes de empezar',
                style: Theme.of(context).textTheme.headlineLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Potenzia te ayuda a planificar menús semanales basados en '
                'dieta mediterránea. La información nutricional es '
                'orientativa y NO sustituye el consejo de un médico, '
                'dietista-nutricionista u otro profesional sanitario. '
                'Consulta siempre a un profesional ante cualquier duda de '
                'salud, alergia o condición médica.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.55,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 24),
              InkWell(
                onTap: () => setState(() => _aceptado = !_aceptado),
                borderRadius: BorderRadius.circular(AppRadius.chip),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _Checkbox(value: _aceptado),
                      const SizedBox(width: 12),
                      const Text(
                        'He leído y entiendo el aviso',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _aceptado
                    ? () async {
                        await ref.read(disclaimerRepoProvider).accept();
                        ref.invalidate(disclaimerAceptadoProvider);
                        if (context.mounted) context.go('/onboarding');
                      }
                    : null,
                child: const Text('ACEPTO Y CONTINUAR'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {},
                child: const Text('Términos y condiciones'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: const [
        Icon(Icons.eco, size: 22, color: AppColors.primary),
        SizedBox(width: 6),
        Text(
          'Potenzia',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: 24,
              left: 24,
              child: _Circle(
                size: 128,
                color: AppColors.primary.withValues(alpha: 0.12),
                filled: false,
              ),
            ),
            Positioned(
              bottom: 24,
              right: 24,
              child: _Circle(
                size: 96,
                color: AppColors.primarySoft.withValues(alpha: 0.18),
                filled: true,
              ),
            ),
            const Icon(
              Icons.restaurant_menu,
              size: 96,
              color: AppColors.primary,
            ),
            Positioned(
              top: 32,
              right: 64,
              child: _Dot(color: AppColors.accent.withValues(alpha: 0.7), size: 10),
            ),
            Positioned(
              bottom: 56,
              left: 48,
              child: _Dot(
                  color: AppColors.primary.withValues(alpha: 0.4), size: 6),
            ),
          ],
        ),
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  final double size;
  final Color color;
  final bool filled;
  const _Circle({required this.size, required this.color, required this.filled});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? color : null,
        border: filled ? null : Border.all(color: color, width: 1.5),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final Color color;
  final double size;
  const _Dot({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _Checkbox extends StatelessWidget {
  final bool value;
  const _Checkbox({required this.value});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: value ? AppColors.primary : Colors.white,
        border: Border.all(color: AppColors.primary, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: value
          ? const Icon(Icons.check, size: 16, color: Colors.white)
          : null,
    );
  }
}

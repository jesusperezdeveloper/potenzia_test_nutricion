import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';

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
      appBar: AppBar(title: const Text('Antes de empezar')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Información importante',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Esta aplicación genera menús semanales mediterráneos con fines '
                        'orientativos. No sustituye el consejo de un profesional sanitario '
                        '(médico, nutricionista o dietista).',
                        style: TextStyle(fontSize: 15, height: 1.5),
                      ),
                      const SizedBox(height: 14),
                      _bullet('No es apta para personas con alergias alimentarias.'),
                      _bullet('No es apta para personas con intolerancias.'),
                      _bullet(
                          'No es apta para personas con condiciones médicas (diabetes, '
                          'hipertensión severa, enfermedad renal crónica, etc.).'),
                      _bullet('No está indicada para embarazadas, lactantes ni menores.'),
                      _bullet(
                          'No está pensada para deportistas de alto rendimiento ni '
                          'dietas vegetarianas, veganas o pescetarianas.'),
                      const SizedBox(height: 14),
                      const Text(
                        'Tus datos se almacenan únicamente en este dispositivo. La app '
                        'funciona sin conexión y no envía información a ningún servidor.',
                        style: TextStyle(fontSize: 15, height: 1.5),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Si desinstalas la app o cambias de dispositivo, perderás tus datos.',
                        style: TextStyle(fontSize: 15, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              CheckboxListTile(
                value: _aceptado,
                onChanged: (v) => setState(() => _aceptado = v ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text('He leído y entiendo lo anterior'),
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _aceptado
                    ? () async {
                        await ref.read(disclaimerRepoProvider).accept();
                        ref.invalidate(disclaimerAceptadoProvider);
                        if (context.mounted) context.go('/onboarding');
                      }
                    : null,
                child: const Text('Continuar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bullet(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('•  ', style: TextStyle(fontSize: 15)),
            Expanded(
              child: Text(text, style: const TextStyle(fontSize: 15, height: 1.4)),
            ),
          ],
        ),
      );
}

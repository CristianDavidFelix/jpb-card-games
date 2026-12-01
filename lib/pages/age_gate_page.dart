import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../app/services.dart';
import '../app/theme.dart';
import '../widgets/background.dart';
import '../widgets/common.dart';
import 'home_page.dart';

/// Verificación de mayoría de edad (requisito de las tiendas para apps
/// relacionadas con alcohol).
class AgeGatePage extends StatefulWidget {
  const AgeGatePage({super.key});

  @override
  State<AgeGatePage> createState() => _AgeGatePageState();
}

class _AgeGatePageState extends State<AgeGatePage> {
  bool _denied = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PartyBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  width: 110,
                  height: 110,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: JColors.primaryGradient,
                  ),
                  child: Text('+18', style: JText.title(44)),
                ).animate().scale(curve: Curves.elasticOut, duration: 900.ms),
                const SizedBox(height: 28),
                Text(
                  _denied
                      ? 'Vuelve cuando seas mayor 😉'
                      : '¿Eres mayor de 18 años?',
                  textAlign: TextAlign.center,
                  style: JText.title(34),
                ),
                const SizedBox(height: 12),
                Text(
                  'JPB es para adultos. Contiene juegos con alcohol y '
                  'contenido para mayores.',
                  textAlign: TextAlign.center,
                  style: JText.text(15, color: JColors.textMuted),
                ),
                const Spacer(),
                if (!_denied) ...[
                  JButton(
                    label: 'Sí, tengo 18 o más',
                    icon: Icons.check_rounded,
                    onTap: () {
                      Storage.ageConfirmed = true;
                      Navigator.of(context)
                          .pushReplacement(fadeRoute(const HomePage()));
                    },
                  ),
                  const SizedBox(height: 12),
                  JButton(
                    label: 'No',
                    outlined: true,
                    onTap: () => setState(() => _denied = true),
                  ),
                ] else
                  JButton(
                    label: 'Salir',
                    outlined: true,
                    onTap: () => SystemNavigator.pop(),
                  ),
                const SizedBox(height: 20),
                Text(
                  '🍻 Bebe con responsabilidad. Si tomas, no manejes.',
                  textAlign: TextAlign.center,
                  style: JText.text(13, color: JColors.textMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

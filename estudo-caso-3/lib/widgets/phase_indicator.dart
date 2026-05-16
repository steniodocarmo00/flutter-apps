import 'package:flutter/material.dart';

/// Indicador visual animado da fase atual do exercício.
///
/// Exibe um texto com fundo colorido arredondado que muda de acordo
/// com o estado (ex: "Descendo", "Subindo").
class PhaseIndicator extends StatelessWidget {
  final String phaseText;
  final Color phaseColor;

  const PhaseIndicator({
    super.key,
    required this.phaseText,
    required this.phaseColor,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: phaseColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: phaseColor.withValues(alpha: 0.3),
        ),
      ),
      child: Text(
        phaseText,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: phaseColor,
        ),
      ),
    );
  }
}

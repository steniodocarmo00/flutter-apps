import 'package:flutter/material.dart';

/// Cabeçalho reaproveitável para as telas de treino.
///
/// Exibe o botão de voltar, o card indicando a série atual e o cronômetro.
class WorkoutHeader extends StatelessWidget {
  final int currentSet;
  final int totalSets;
  final String elapsedTime;
  final Color accentColor;
  final VoidCallback onBackPressed;

  const WorkoutHeader({
    super.key,
    required this.currentSet,
    required this.totalSets,
    required this.elapsedTime,
    required this.accentColor,
    required this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: onBackPressed,
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white70),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'Série $currentSet de $totalSets',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: accentColor,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A2E),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.timer_outlined, size: 16, color: Colors.white54),
              const SizedBox(width: 6),
              Text(
                elapsedTime,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

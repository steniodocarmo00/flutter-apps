import 'package:flutter/material.dart';

/// Barra de progresso linear indicando o total de repetições realizadas
/// em relação ao total do treino (todas as séries somadas).
class TotalProgressBar extends StatelessWidget {
  final int totalRepsCompleted;
  final int totalRepsTarget;
  final double progress;
  final Color accentColor;

  const TotalProgressBar({
    super.key,
    required this.totalRepsCompleted,
    required this.totalRepsTarget,
    required this.progress,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Progresso total',
              style: TextStyle(fontSize: 13, color: Colors.white54),
            ),
            Text(
              '$totalRepsCompleted de $totalRepsTarget reps',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: Colors.white10,
            valueColor: AlwaysStoppedAnimation<Color>(accentColor),
          ),
        ),
      ],
    );
  }
}

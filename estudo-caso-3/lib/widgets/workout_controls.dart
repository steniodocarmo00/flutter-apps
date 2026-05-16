import 'package:flutter/material.dart';

/// Botão de controle principal (Iniciar / Pausar / Retomar).
class WorkoutControls extends StatelessWidget {
  final bool isWorkoutActive;
  final bool isWorkoutFinished;
  final bool hasStarted;
  final Color accentColor;
  final VoidCallback onToggle;

  const WorkoutControls({
    super.key,
    required this.isWorkoutActive,
    required this.isWorkoutFinished,
    required this.hasStarted,
    required this.accentColor,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    if (isWorkoutFinished) {
      return const SizedBox.shrink();
    }

    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 56,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: isWorkoutActive ? Colors.redAccent : accentColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: onToggle,
              icon: Icon(
                isWorkoutActive ? Icons.pause_rounded : Icons.play_arrow_rounded,
                size: 28,
                color: Colors.white,
              ),
              label: Text(
                isWorkoutActive ? 'Pausar' : (hasStarted ? 'Retomar' : 'Iniciar'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

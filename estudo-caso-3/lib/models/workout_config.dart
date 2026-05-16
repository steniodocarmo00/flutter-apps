enum WorkoutMode {
  squat,
  pushup,
}

class WorkoutConfig {
  final WorkoutMode mode;
  final int repsPerSet;
  final int totalSets;
  final int restSeconds;

  const WorkoutConfig({
    required this.mode,
    required this.repsPerSet,
    required this.totalSets,
    this.restSeconds = 60,
  });

  String get modeName {
    switch (mode) {
      case WorkoutMode.squat:
        return 'Agachamento';
      case WorkoutMode.pushup:
        return 'Flexão Inteligente';
    }
  }

  String get modeEmoji {
    switch (mode) {
      case WorkoutMode.squat:
        return '💪';
      case WorkoutMode.pushup:
        return '💪';
    }
  }

  int get totalReps => repsPerSet * totalSets;
}

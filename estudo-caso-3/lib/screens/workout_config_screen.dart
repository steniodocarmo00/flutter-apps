import 'package:flutter/material.dart';
import '../models/workout_config.dart';

class WorkoutConfigScreen extends StatefulWidget {
  final WorkoutMode mode;

  const WorkoutConfigScreen({super.key, required this.mode});

  @override
  State<WorkoutConfigScreen> createState() => _WorkoutConfigScreenState();
}

class _WorkoutConfigScreenState extends State<WorkoutConfigScreen> {
  int _repsPerSet = 10;
  int _totalSets = 3;
  int _restSeconds = 60;

  List<Color> get _gradientColors {
    if (widget.mode == WorkoutMode.squat) {
      return const [Color(0xFF6C63FF), Color(0xFF3F37C9)];
    }
    return const [Color(0xFFFF6B6B), Color(0xFFEE5A24)];
  }

  Color get _accentColor => _gradientColors[0];

  @override
  Widget build(BuildContext context) {
    final config = WorkoutConfig(
      mode: widget.mode,
      repsPerSet: _repsPerSet,
      totalSets: _totalSets,
      restSeconds: _restSeconds,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('Configurar ${config.modeName}'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              const SizedBox(height: 16),

              _WorkoutPreviewCard(
                config: config,
                gradientColors: _gradientColors,
              ),

              const SizedBox(height: 32),

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _ConfigTile(
                        icon: Icons.repeat,
                        label: 'Repetições por série',
                        value: _repsPerSet,
                        min: 1,
                        max: 50,
                        accentColor: _accentColor,
                        onChanged: (v) => setState(() => _repsPerSet = v),
                      ),

                      const SizedBox(height: 20),

                      _ConfigTile(
                        icon: Icons.format_list_numbered,
                        label: 'Quantidade de séries',
                        value: _totalSets,
                        min: 1,
                        max: 20,
                        accentColor: _accentColor,
                        onChanged: (v) => setState(() => _totalSets = v),
                      ),

                      const SizedBox(height: 20),

                      _RestTimeTile(
                        value: _restSeconds,
                        accentColor: _accentColor,
                        onChanged: (v) => setState(() => _restSeconds = v),
                      ),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(bottom: 24.0, top: 16.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _accentColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        '/workout',
                        arguments: config,
                      );
                    },
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.play_arrow_rounded, size: 28),
                        SizedBox(width: 8),
                        Text(
                          'Iniciar Treino',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorkoutPreviewCard extends StatelessWidget {
  final WorkoutConfig config;
  final List<Color> gradientColors;

  const _WorkoutPreviewCard({
    required this.config,
    required this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        boxShadow: [
          BoxShadow(
            color: gradientColors[0].withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            config.modeName,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _PreviewStat(
                label: 'Repetições',
                value: '${config.repsPerSet}',
                icon: Icons.repeat,
              ),
              _PreviewDivider(),
              _PreviewStat(
                label: 'Séries',
                value: '${config.totalSets}',
                icon: Icons.format_list_numbered,
              ),
              _PreviewDivider(),
              _PreviewStat(
                label: 'Total',
                value: '${config.totalReps}',
                icon: Icons.functions,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PreviewStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _PreviewStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.white70),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }
}

class _PreviewDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      width: 1,
      color: Colors.white24,
    );
  }
}

class _ConfigTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final int value;
  final int min;
  final int max;
  final Color accentColor;
  final ValueChanged<int> onChanged;

  const _ConfigTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.accentColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white10,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accentColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),

          _ValueStepper(
            value: value,
            min: min,
            max: max,
            accentColor: accentColor,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _ValueStepper extends StatelessWidget {
  final int value;
  final int min;
  final int max;
  final Color accentColor;
  final ValueChanged<int> onChanged;

  const _ValueStepper({
    required this.value,
    required this.min,
    required this.max,
    required this.accentColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0D0D1A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepperButton(
            icon: Icons.remove,
            enabled: value > min,
            onTap: () {
              if (value > min) onChanged(value - 1);
            },
          ),
          SizedBox(
            width: 44,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: accentColor,
              ),
            ),
          ),
          _StepperButton(
            icon: Icons.add,
            enabled: value < max,
            onTap: () {
              if (value < max) onChanged(value + 1);
            },
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _StepperButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 20,
          color: enabled ? Colors.white : Colors.white24,
        ),
      ),
    );
  }
}

class _RestTimeTile extends StatelessWidget {
  final int value;
  final Color accentColor;
  final ValueChanged<int> onChanged;

  const _RestTimeTile({
    required this.value,
    required this.accentColor,
    required this.onChanged,
  });

  static const List<int> _presets = [30, 45, 60, 90, 120];

  String _formatTime(int seconds) {
    if (seconds < 60) return '${seconds}s';
    final min = seconds ~/ 60;
    final sec = seconds % 60;
    if (sec == 0) return '${min}min';
    return '${min}m${sec}s';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white10,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.timer, color: accentColor, size: 22),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Text(
                  'Descanso entre séries',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
              Text(
                _formatTime(value),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: accentColor,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _presets.map((preset) {
              final isSelected = value == preset;
              return GestureDetector(
                onTap: () => onChanged(preset),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? accentColor
                        : const Color(0xFF0D0D1A),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? accentColor : Colors.white12,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    _formatTime(preset),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? Colors.white : Colors.white54,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

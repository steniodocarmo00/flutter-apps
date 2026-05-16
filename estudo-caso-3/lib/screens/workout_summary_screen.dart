import 'package:flutter/material.dart';
import '../models/workout_config.dart';
import '../widgets/progress_ring.dart';

class WorkoutSummaryScreen extends StatelessWidget {
  final WorkoutConfig config;
  final int totalReps;
  final int completedSets;
  final Duration totalDuration;
  final List<Duration> setDurations;

  const WorkoutSummaryScreen({
    super.key,
    required this.config,
    required this.totalReps,
    required this.completedSets,
    required this.totalDuration,
    required this.setDurations,
  });

  bool get goalReached =>
      totalReps >= config.totalReps && completedSets >= config.totalSets;

  double get completionPercent =>
      (totalReps / config.totalReps).clamp(0.0, 1.0);

  String _formatDuration(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (hours > 0) {
      return '$hours:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  Duration get avgSetDuration {
    if (setDurations.isEmpty) return Duration.zero;
    final totalMs =
        setDurations.fold<int>(0, (sum, d) => sum + d.inMilliseconds);
    return Duration(milliseconds: totalMs ~/ setDurations.length);
  }

  List<Color> get _gradientColors {
    if (config.mode == WorkoutMode.squat) {
      return const [Color(0xFF6C63FF), Color(0xFF3F37C9)];
    }
    return const [Color(0xFFFF6B6B), Color(0xFFEE5A24)];
  }

  Color get _accentColor => _gradientColors[0];

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                const SizedBox(height: 32),

                _buildResultHeader(context),

                const SizedBox(height: 32),

                ProgressRing(
                  progress: completionPercent,
                  centerText: '${(completionPercent * 100).toInt()}%',
                  bottomLabel: goalReached ? 'Completo!' : 'Concluído',
                  size: 180,
                  strokeWidth: 14,
                  progressColor: goalReached
                      ? const Color(0xFF4ECB71)
                      : _accentColor,
                ),

                const SizedBox(height: 40),

                _buildStatsGrid(),

                const SizedBox(height: 24),

                if (setDurations.isNotEmpty) ...[
                  _buildSetDetails(),
                  const SizedBox(height: 24),
                ],

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _accentColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context)
                          .popUntil((route) => route.isFirst);
                    },
                    icon: const Icon(Icons.home_rounded),
                    label: const Text(
                      'Voltar ao Início',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultHeader(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: goalReached
                ? const Color(0xFF4ECB71).withValues(alpha: 0.15)
                : Colors.amber.withValues(alpha: 0.15),
          ),
          child: Icon(
            goalReached
                ? Icons.emoji_events_rounded
                : Icons.sports_score_rounded,
            size: 48,
            color: goalReached ? const Color(0xFF4ECB71) : Colors.amber,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          goalReached ? 'Treino Completo' : 'Treino Finalizado',
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          config.modeName,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: _accentColor,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.repeat,
                label: 'Repetições',
                value: '$totalReps',
                subtitle: 'de ${config.totalReps}',
                color: _accentColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.format_list_numbered,
                label: 'Séries',
                value: '$completedSets',
                subtitle: 'de ${config.totalSets}',
                color: _accentColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.timer,
                label: 'Tempo Total',
                value: _formatDuration(totalDuration),
                subtitle: 'duração',
                color: _accentColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.speed,
                label: 'Média/Série',
                value: _formatDuration(avgSetDuration),
                subtitle: 'por série',
                color: _accentColor,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSetDetails() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Detalhes por série',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          ...setDurations.asMap().entries.map((entry) {
            final index = entry.key;
            final duration = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: _accentColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _accentColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Série ${index + 1}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${config.repsPerSet} reps',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white54,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    _formatDuration(duration),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String subtitle;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white54,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white38,
            ),
          ),
        ],
      ),
    );
  }
}

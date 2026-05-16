import 'dart:async';
import 'package:flutter/material.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../models/workout_config.dart';
import '../services/pushup_detector.dart';
import '../widgets/progress_ring.dart';
import '../widgets/rest_timer_dialog.dart';
import '../widgets/workout_header.dart';
import '../widgets/total_progress_bar.dart';
import '../widgets/workout_controls.dart';
import '../widgets/phase_indicator.dart';

class PushupWorkoutScreen extends StatefulWidget {
  final WorkoutConfig config;

  const PushupWorkoutScreen({super.key, required this.config});

  @override
  State<PushupWorkoutScreen> createState() => _PushupWorkoutScreenState();
}

class _PushupWorkoutScreenState extends State<PushupWorkoutScreen> {
  late PushupDetector _detector;

  int _currentRep = 0;
  int _currentSet = 1;
  int _totalRepsCompleted = 0;
  bool _isWorkoutActive = false;
  bool _isWorkoutFinished = false;
  PushupPhase _currentPhase = PushupPhase.idle;
  bool _isNear = false;

  final Stopwatch _stopwatch = Stopwatch();
  Timer? _uiTimer;
  String _elapsedTime = '00:00';

  final List<Duration> _setDurations = [];
  DateTime? _setStartTime;

  Color get _accentColor => const Color(0xFFFF6B6B);

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();

    _detector = PushupDetector(
      onRepCounted: _onRepCounted,
      onPhaseChanged: (phase) {
        if (mounted) setState(() => _currentPhase = phase);
      },
      onProximityUpdate: (near) {
        if (mounted) setState(() => _isNear = near);
      },
    );
  }

  @override
  void dispose() {
    _detector.dispose();
    _uiTimer?.cancel();
    WakelockPlus.disable();
    super.dispose();
  }

  void _startWorkout() {
    setState(() {
      _isWorkoutActive = true;
      _setStartTime = DateTime.now();
    });
    _stopwatch.start();
    _detector.start();
    _startUiTimer();
  }

  void _pauseWorkout() {
    setState(() => _isWorkoutActive = false);
    _stopwatch.stop();
    _detector.stop();
    _uiTimer?.cancel();
  }

  void _startUiTimer() {
    _uiTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          final elapsed = _stopwatch.elapsed;
          final minutes =
              elapsed.inMinutes.remainder(60).toString().padLeft(2, '0');
          final seconds =
              elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
          _elapsedTime = '$minutes:$seconds';
        });
      }
    });
  }

  void _onRepCounted(int count) {
    if (!mounted || _isWorkoutFinished) return;

    setState(() {
      _currentRep = count;
      _totalRepsCompleted++;
    });

    if (_currentRep >= widget.config.repsPerSet) {
      _onSetCompleted();
    }
  }

  void _onSetCompleted() {
    if (_setStartTime != null) {
      _setDurations.add(DateTime.now().difference(_setStartTime!));
    }

    if (_currentSet >= widget.config.totalSets) {
      _finishWorkout();
    } else {
      _detector.stop();
      _detector.resetCount();
      _stopwatch.stop();
      _uiTimer?.cancel();

      setState(() {
        _isWorkoutActive = false;
        _currentRep = 0;
        _currentSet++;
      });

      _showRestDialog();
    }
  }

  void _showRestDialog() async {
    await RestTimerDialog.show(
      context,
      durationSeconds: widget.config.restSeconds,
      currentSet: _currentSet,
      totalSets: widget.config.totalSets,
      accentColor: _accentColor,
    );
    if (mounted) {
      _startWorkout();
    }
  }

  void _finishWorkout() {
    _detector.stop();
    _stopwatch.stop();
    _uiTimer?.cancel();

    setState(() {
      _isWorkoutActive = false;
      _isWorkoutFinished = true;
    });

    Navigator.pushReplacementNamed(
      context,
      '/summary',
      arguments: {
        'config': widget.config,
        'totalReps': _totalRepsCompleted,
        'completedSets': _currentSet,
        'totalDuration': _stopwatch.elapsed,
        'setDurations': _setDurations,
      },
    );
  }

  Future<bool> _onWillPop() async {
    if (!_isWorkoutActive) return true;

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Encerrar treino?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'O progresso atual será perdido.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Continuar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: const Text('Encerrar'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  String get _phaseText {
    switch (_currentPhase) {
      case PushupPhase.idle:
        return _isWorkoutActive ? 'Aguardando movimento...' : 'Pausado';
      case PushupPhase.near:
        return '⬇️ Corpo próximo!';
      case PushupPhase.far:
        return '⬆️ Corpo afastado';
    }
  }

  Color get _phaseColor {
    switch (_currentPhase) {
      case PushupPhase.idle:
        return Colors.white38;
      case PushupPhase.near:
        return const Color(0xFFFF6B6B);
      case PushupPhase.far:
        return const Color(0xFF4ECB71);
    }
  }

  @override
  Widget build(BuildContext context) {
    final setProgress = _currentRep / widget.config.repsPerSet;
    final totalProgress = _totalRepsCompleted / widget.config.totalReps;

    return PopScope(
      canPop: !_isWorkoutActive,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          final shouldPop = await _onWillPop();
          if (shouldPop && context.mounted) {
            Navigator.of(context).pop();
          }
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                WorkoutHeader(
                  currentSet: _currentSet,
                  totalSets: widget.config.totalSets,
                  elapsedTime: _elapsedTime,
                  accentColor: _accentColor,
                  onBackPressed: () async {
                    if (_isWorkoutActive) {
                      final shouldPop = await _onWillPop();
                      if (shouldPop && context.mounted) Navigator.of(context).pop();
                    } else {
                      Navigator.of(context).pop();
                    }
                  },
                ),

                const SizedBox(height: 24),

                // Instrução de posicionamento (antes de iniciar)
                if (!_isWorkoutActive && _stopwatch.elapsedMilliseconds == 0)
                  _buildInstructions(),

                // Progress Ring central
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Indicador visual de proximidade
                        _buildProximityIndicator(),

                        const SizedBox(height: 24),

                        // Progresso da série atual
                        ProgressRing(
                          progress: setProgress,
                          centerText: '$_currentRep',
                          bottomLabel: 'de ${widget.config.repsPerSet}',
                          size: 200,
                          strokeWidth: 14,
                          progressColor: _accentColor,
                        ),

                        const SizedBox(height: 20),

                        // Indicador de fase
                        PhaseIndicator(
                          phaseText: _phaseText,
                          phaseColor: _phaseColor,
                        ),
                      ],
                    ),
                  ),
                ),

                // Barra de progresso total
                TotalProgressBar(
                  totalRepsCompleted: _totalRepsCompleted,
                  totalRepsTarget: widget.config.totalReps,
                  progress: totalProgress,
                  accentColor: _accentColor,
                ),

                const SizedBox(height: 16),

                // Botões de controle
                WorkoutControls(
                  isWorkoutActive: _isWorkoutActive,
                  isWorkoutFinished: _isWorkoutFinished,
                  hasStarted: _stopwatch.elapsedMilliseconds > 0,
                  accentColor: _accentColor,
                  onToggle: _isWorkoutActive ? _pauseWorkout : _startWorkout,
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInstructions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _accentColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _accentColor.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.phone_android, color: _accentColor, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Posicione o celular no chão',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _accentColor,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Tela para cima, abaixo do seu peito',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProximityIndicator() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _isNear
            ? _accentColor.withValues(alpha: 0.3)
            : Colors.white.withValues(alpha: 0.05),
        border: Border.all(
          color: _isNear
              ? _accentColor
              : Colors.white.withValues(alpha: 0.1),
          width: 2,
        ),
        boxShadow: _isNear
            ? [
                BoxShadow(
                  color: _accentColor.withValues(alpha: 0.4),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ]
            : [],
      ),
      child: Icon(
        _isNear ? Icons.sensors : Icons.sensors_off,
        color: _isNear ? _accentColor : Colors.white24,
        size: 28,
      ),
    );
  }

}

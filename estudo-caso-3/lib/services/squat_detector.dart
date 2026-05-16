import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';

enum SquatPhase {
  idle,
  descending,
  ascending,
}

class SquatDetector {
  final Function(int count) onRepCounted;
  final Function(SquatPhase phase)? onPhaseChanged;
  final Function(double filteredY)? onAccelerometerUpdate;

  final double _descendThreshold;
  final double _ascendThreshold;
  final Duration _debounceTime;

  SquatPhase _currentPhase = SquatPhase.idle;
  int _repCount = 0;
  double _filteredY = 9.8;
  DateTime _lastRepTime = DateTime.now();
  StreamSubscription<AccelerometerEvent>? _subscription;
  bool _isActive = false;

  final double _alpha = 0.15;

  SquatDetector({
    required this.onRepCounted,
    this.onPhaseChanged,
    this.onAccelerometerUpdate,
    double descendThreshold = 8.5,
    double ascendThreshold = 10.5,
    Duration debounceTime = const Duration(milliseconds: 800),
  })  : _descendThreshold = descendThreshold,
        _ascendThreshold = ascendThreshold,
        _debounceTime = debounceTime;

  void start() {
    if (_isActive) return;
    _isActive = true;
    _repCount = 0;
    _currentPhase = SquatPhase.idle;
    _filteredY = 9.8;
    _lastRepTime = DateTime.now();

    _subscription = accelerometerEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).listen(
      _processEvent,
      onError: (error) {
      },
    );
  }

  void stop() {
    _isActive = false;
    _subscription?.cancel();
    _subscription = null;
  }

  void resetCount() {
    _repCount = 0;
  }

  int get repCount => _repCount;

  SquatPhase get currentPhase => _currentPhase;

  void _processEvent(AccelerometerEvent event) {
    if (!_isActive) return;

    _filteredY = _alpha * event.y + (1 - _alpha) * _filteredY;

    onAccelerometerUpdate?.call(_filteredY);

    final previousPhase = _currentPhase;

    switch (_currentPhase) {
      case SquatPhase.idle:
        if (_filteredY < _descendThreshold) {
          _currentPhase = SquatPhase.descending;
        }
        break;

      case SquatPhase.descending:
        if (_filteredY > _ascendThreshold) {
          _currentPhase = SquatPhase.ascending;
        }
        break;

      case SquatPhase.ascending:
        final now = DateTime.now();
        if (now.difference(_lastRepTime) > _debounceTime) {
          _repCount++;
          _lastRepTime = now;
          onRepCounted(_repCount);
        }
        _currentPhase = SquatPhase.idle;
        break;
    }

    if (_currentPhase != previousPhase) {
      onPhaseChanged?.call(_currentPhase);
    }
  }

  void dispose() {
    stop();
  }
}

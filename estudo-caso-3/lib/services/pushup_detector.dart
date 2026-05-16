import 'dart:async';
import 'package:proximity_sensor/proximity_sensor.dart';

enum PushupPhase {
  idle,
  near,
  far,
}

class PushupDetector {
  final Function(int count) onRepCounted;
  final Function(PushupPhase phase)? onPhaseChanged;
  final Function(bool isNear)? onProximityUpdate;

  final Duration _debounceTime;

  PushupPhase _currentPhase = PushupPhase.idle;
  int _repCount = 0;
  bool _hasBeenNear = false;
  DateTime _lastRepTime = DateTime.now();
  StreamSubscription<int>? _subscription;
  bool _isActive = false;

  PushupDetector({
    required this.onRepCounted,
    this.onPhaseChanged,
    this.onProximityUpdate,
    Duration debounceTime = const Duration(milliseconds: 600),
  }) : _debounceTime = debounceTime;

  void start() {
    if (_isActive) return;
    _isActive = true;
    _repCount = 0;
    _currentPhase = PushupPhase.idle;
    _hasBeenNear = false;
    _lastRepTime = DateTime.now();

    _subscription = ProximitySensor.events.listen(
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
    _hasBeenNear = false;
  }

  int get repCount => _repCount;

  PushupPhase get currentPhase => _currentPhase;

  void _processEvent(int proximityValue) {
    if (!_isActive) return;

    final bool isNear = proximityValue < 1;

    onProximityUpdate?.call(isNear);

    final previousPhase = _currentPhase;

    if (isNear) {
      _currentPhase = PushupPhase.near;
      _hasBeenNear = true;
    } else {
      _currentPhase = PushupPhase.far;

      if (_hasBeenNear) {
        final now = DateTime.now();
        if (now.difference(_lastRepTime) > _debounceTime) {
          _repCount++;
          _lastRepTime = now;
          _hasBeenNear = false;
          onRepCounted(_repCount);
        }
      }
    }

    if (_currentPhase != previousPhase) {
      onPhaseChanged?.call(_currentPhase);
    }
  }

  void dispose() {
    stop();
  }
}

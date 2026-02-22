import 'dart:async';
import 'dart:math';

import 'package:sensors_plus/sensors_plus.dart';

/// Emits a void event on [onShake] whenever the shake gesture is detected.
///
/// Criteria: 3 shakes (magnitude > [threshold]) within [windowDuration].
class ShakeDetectorService {
  final double threshold;
  final Duration windowDuration;
  final int requiredShakes;

  ShakeDetectorService({
    this.threshold = 15.0,
    this.windowDuration = const Duration(seconds: 2),
    this.requiredShakes = 3,
  });

  final StreamController<void> _shakeController =
  StreamController<void>.broadcast();

  Stream<void> get onShake => _shakeController.stream;

  StreamSubscription<UserAccelerometerEvent>? _subscription;

  /// Timestamps of the last N shake peaks within the window.
  final List<DateTime> _shakeTimes = [];

  void startListening() {
    _subscription = userAccelerometerEventStream(
      samplingPeriod: SensorInterval.normalInterval,
    ).listen(_onAccelerometerEvent);
  }

  void _onAccelerometerEvent(UserAccelerometerEvent event) {
    final magnitude =
    sqrt(event.x * event.x + event.y * event.y + event.z * event.z);

    if (magnitude >= threshold) {
      final now = DateTime.now();

      // Purge events outside the rolling window.
      _shakeTimes.removeWhere(
            (t) => now.difference(t) > windowDuration,
      );

      _shakeTimes.add(now);

      if (_shakeTimes.length >= requiredShakes) {
        _shakeTimes.clear();
        if (!_shakeController.isClosed) {
          _shakeController.add(null);
        }
      }
    }
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    await _shakeController.close();
  }
}

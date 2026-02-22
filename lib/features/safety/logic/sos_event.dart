import 'package:equatable/equatable.dart';

abstract class SOSEvent extends Equatable {
  const SOSEvent();

  @override
  List<Object?> get props => [];
}

/// Fired by ShakeDetectorService when shake threshold is met.
class ShakeDetected extends SOSEvent {
  const ShakeDetected();
}

/// Called when the user manually resets back to idle.
class ResetSOS extends SOSEvent {
  const ResetSOS();
}

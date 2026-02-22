import 'package:equatable/equatable.dart';

abstract class SOSState extends Equatable {
  const SOSState();

  @override
  List<Object?> get props => [];
}

/// Idle — monitoring for shakes.
class SOSIdle extends SOSState {
  const SOSIdle();
}

/// Recording has started AND calls are being triggered simultaneously.
class SOSActive extends SOSState {
  final String filePath;
  final int currentCallIndex;       // which contact is being called now
  final int totalContacts;

  const SOSActive({
    required this.filePath,
    required this.currentCallIndex,
    required this.totalContacts,
  });

  @override
  List<Object?> get props => [filePath, currentCallIndex, totalContacts];
}

/// All calls done, recording still running.
class SOSRecordingOnly extends SOSState {
  final String filePath;
  const SOSRecordingOnly({required this.filePath});

  @override
  List<Object?> get props => [filePath];
}

class SOSError extends SOSState {
  final String message;
  const SOSError({required this.message});

  @override
  List<Object?> get props => [message];
}

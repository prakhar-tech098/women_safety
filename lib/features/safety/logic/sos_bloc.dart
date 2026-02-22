import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/sos_service.dart';
import '../services/shake_detector_service.dart';
import 'sos_event.dart';
import 'sos_state.dart';

class SOSBloc extends Bloc<SOSEvent, SOSState> {
  final SOSService _sosService;
  final ShakeDetectorService _shakeDetectorService;

  StreamSubscription<void>? _shakeSubscription;

  SOSBloc({
    required SOSService sosService,
    required ShakeDetectorService shakeDetectorService,
  })  : _sosService = sosService,
        _shakeDetectorService = shakeDetectorService,
        super(const SOSIdle()) {
    on<ShakeDetected>(_onShakeDetected);
    on<ResetSOS>(_onResetSOS);
    _startListening();
  }

  void _startListening() {
    _shakeSubscription = _shakeDetectorService.onShake.listen((_) {
      if (state is SOSIdle) {
        add(const ShakeDetected());
      }
    });
  }

  Future<void> _onShakeDetected(
      ShakeDetected event,
      Emitter<SOSState> emit,
      ) async {
    try {
      final contacts = kEmergencyContacts;

      // ── Step 1: Start recording IMMEDIATELY ───────────────────────────────
      final filePath = await _sosService.startRecording();

      // ── Step 2: Call all contacts simultaneously with recording ────────────
      // Call the first contact right away, then cycle through the rest.
      // Each call opens the dialer — user sees it instantly.
      for (int i = 0; i < contacts.length; i++) {
        // Emit state so UI shows which contact is being called
        emit(SOSActive(
          filePath: filePath,
          currentCallIndex: i,
          totalContacts: contacts.length,
        ));

        // Open the dialer for this contact (recording keeps running in background)
        await _sosService.callNumber(contacts[i]);

        // Give user 3 seconds between each contact dial
        // so they can see/interact with each call screen
        if (i < contacts.length - 1) {
          await Future.delayed(const Duration(seconds: 3));
        }
      }

      // ── Step 3: All contacts dialled — recording still continues ──────────
      emit(SOSRecordingOnly(filePath: filePath));

      // Stop recording after 60 seconds total
      await Future.delayed(const Duration(seconds: 60));
      await _sosService.stopRecording();

      emit(const SOSIdle());
    } catch (e) {
      emit(SOSError(message: e.toString()));
    }
  }

  Future<void> _onResetSOS(
      ResetSOS event,
      Emitter<SOSState> emit,
      ) async {
    try {
      await _sosService.stopRecording();
    } catch (_) {}
    emit(const SOSIdle());
  }

  @override
  Future<void> close() async {
    await _shakeSubscription?.cancel();
    await _shakeDetectorService.dispose();
    await _sosService.stopRecording();
    return super.close();
  }
}

import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:url_launcher/url_launcher.dart';

/// Pre-defined emergency contacts.
const List<String> kEmergencyContacts = [
  '+919971087537', // Contact 1
  '+919310370575', // Contact 2
];

class SOSService {
  final AudioRecorder _recorder = AudioRecorder();

  Future<String> startRecording() async {
    final isPermitted = await _recorder.hasPermission();
    if (!isPermitted) {
      throw Exception('Microphone permission not granted.');
    }

    // Save directly to Downloads folder — always visible on any Android version.
    // Falls back to app documents directory if Downloads is unavailable.
    final dir = Directory('/storage/emulated/0/Download/SafeGuardAI');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    // Fallback in case the Downloads path isn't writable
    final testFile = File('${dir.path}/.test');
    bool canWrite = false;
    try {
      await testFile.create();
      await testFile.delete();
      canWrite = true;
    } catch (_) {
      canWrite = false;
    }

    final finalDir = canWrite ? dir.path : (await getApplicationDocumentsDirectory()).path;

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final filePath = '$finalDir/sos_$timestamp.m4a';

    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 128000,
        sampleRate: 44100,
      ),
      path: filePath,
    );

    return filePath;
  }

  Future<void> stopRecording() async {
    if (await _recorder.isRecording()) {
      await _recorder.stop();
    }
  }

  Future<void> callNumber(String number) async {
    final uri = Uri(scheme: 'tel', path: number);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch dialer for $number');
    }
  }

  void dispose() {
    _recorder.dispose();
  }
}

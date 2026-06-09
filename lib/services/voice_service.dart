import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceService {
  VoiceService._();
  static final VoiceService instance = VoiceService._();

  final SpeechToText _speech = SpeechToText();
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();

  bool _speechAvailable = false;
  String? _recordingPath;

  Future<bool> initSpeech() async {
    _speechAvailable = await _speech.initialize();
    return _speechAvailable;
  }

  bool get isSpeechAvailable => _speechAvailable;

  Future<String?> listen({
    required void Function(String text) onResult,
    String localeId = 'en_US',
    void Function()? onDone,
  }) async {
    if (!_speechAvailable) {
      await initSpeech();
    }
    if (!_speechAvailable) return null;

    var finalText = '';
    await _speech.listen(
      onResult: (result) {
        finalText = result.recognizedWords;
        onResult(finalText);
      },
      listenOptions: SpeechListenOptions(
        localeId: localeId,
        listenMode: ListenMode.confirmation,
      ),
    );
    return finalText;
  }

  Future<void> stopListening() => _speech.stop();

  Future<String?> startRecording() async {
    if (!await _recorder.hasPermission()) return null;
    final dir = await getApplicationDocumentsDirectory();
    final path =
        '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _recorder.start(const RecordConfig(), path: path);
    _recordingPath = path;
    return path;
  }

  Future<String?> stopRecording() async {
    final path = await _recorder.stop();
    return path ?? _recordingPath;
  }

  Future<void> playRecording(String path) async {
    await _player.play(DeviceFileSource(path));
  }

  Future<void> stopPlayback() => _player.stop();

  Future<void> deleteRecording(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<List<LocaleName>> getLocales() => _speech.locales();
}

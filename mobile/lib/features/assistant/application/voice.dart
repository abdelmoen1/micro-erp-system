import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../core/storage/key_value_store.dart';
import '../../../core/providers.dart';

/// Why the microphone could not start.
enum VoiceProblem { unavailable, denied }

/// Speaking to the assistant (the phone's own speech recognition, Arabic) and hearing its replies
/// (the phone's text-to-speech). Both run on the phone: no audio is sent to the Hisbah server.
class AssistantVoice {
  AssistantVoice(this._store);

  final KeyValueStore _store;
  // Made on first use: the plugins are touched only when the person uses the voice.
  late final _speech = SpeechToText();
  late final _tts = FlutterTts();
  bool? _ready;
  String? _locale;
  bool _ttsReady = false;

  /// The listening session now running; a session ends once, with words or with silence.
  int _session = 0;
  bool _ended = true;
  void Function()? _onSilence;

  static const _speakKey = 'assistant.speak_replies';

  bool get listening => _ready == true && _speech.isListening;

  /// Starts listening; [onWords] gets the words so far, [onDone] the last ones when the person
  /// stops, and [onSilence] is called instead when nothing was said (or the recognizer gave up).
  /// Null when it started, otherwise why not.
  Future<VoiceProblem?> listen({
    required void Function(String words) onWords,
    required void Function(String words) onDone,
    void Function()? onSilence,
  }) async {
    VoiceProblem? problem;
    _ready ??= await _speech.initialize(
      onError: (SpeechRecognitionError e) {
        if (e.errorMsg.contains('permission')) problem = VoiceProblem.denied;
        _endSoon(_session);
      },
      onStatus: (status) {
        if (status == SpeechToText.doneStatus || status == SpeechToText.notListeningStatus) _endSoon(_session);
      },
    );
    if (_ready != true) return problem ?? (await _speech.hasPermission ? VoiceProblem.unavailable : VoiceProblem.denied);
    _locale ??= await _arabicLocale();
    if (_ttsReady) await _tts.stop();
    final session = ++_session;
    _ended = false;
    _onSilence = onSilence;
    await _speech.listen(
      onResult: (SpeechRecognitionResult result) {
        if (session != _session || _ended) return;
        if (result.finalResult) {
          _ended = true;
          onDone(result.recognizedWords);
        } else {
          onWords(result.recognizedWords);
        }
      },
      listenOptions: SpeechListenOptions(
        localeId: _locale,
        partialResults: true,
        listenMode: ListenMode.dictation,
        pauseFor: const Duration(seconds: 3),
        listenFor: const Duration(seconds: 45),
        cancelOnError: true,
      ),
    );
    return null;
  }

  /// The recognizer stopped. Its last words may still be on the way, so silence is decided a
  /// moment later, and only if no words came.
  void _endSoon(int session) {
    Future<void>.delayed(const Duration(milliseconds: 800), () {
      if (session != _session || _ended) return;
      _ended = true;
      _onSilence?.call();
    });
  }

  /// Stops listening; nothing more is reported for this session.
  Future<void> stop() async {
    _ended = true;
    if (_ready == true) await _speech.stop();
  }

  /// Palestinian Arabic when the phone has it, then any Arabic, else the phone's default.
  Future<String?> _arabicLocale() async {
    final ids = [for (final l in await _speech.locales()) l.localeId.replaceAll('-', '_')];
    for (final wanted in const ['ar_PS', 'ar_JO', 'ar_EG', 'ar_SA']) {
      if (ids.contains(wanted)) return wanted;
    }
    return ids.where((id) => id.startsWith('ar')).firstOrNull;
  }

  Future<bool> speakReplies() async => (await _store.read(_speakKey)) == '1';

  Future<void> setSpeakReplies(bool on) async {
    await _store.write(_speakKey, on ? '1' : '0');
    if (!on) await quiet();
  }

  /// Says [text]; the future ends when it has been said (or stopped), so the mic can open after it.
  Future<void> speak(String text) async {
    if (text.trim().isEmpty) return;
    if (!_ttsReady) {
      _ttsReady = true;
      for (final lang in const ['ar-PS', 'ar-JO', 'ar-EG', 'ar-SA', 'ar']) {
        if (await _tts.isLanguageAvailable(lang) == true) {
          await _tts.setLanguage(lang);
          break;
        }
      }
      await _tts.setSpeechRate(0.5);
      await _tts.awaitSpeakCompletion(true);
    }
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> quiet() async {
    if (_ttsReady) await _tts.stop();
  }
}

final assistantVoiceProvider = Provider<AssistantVoice>((ref) => AssistantVoice(ref.watch(keyValueStoreProvider)));

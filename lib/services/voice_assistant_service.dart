import 'package:flutter_tts/flutter_tts.dart';
import 'package:shopping_list/providers/items_provider.dart';
import 'package:shopping_list/services/groq_service.dart';
import 'package:shopping_list/services/voice_conversation.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class VoiceAssistantService {
  static const _initialPauseTimeout = Duration(seconds: 5);
  static const _speechPauseTimeout = Duration(seconds: 2);
  static const _maximumListenDuration = Duration(seconds: 10);

  final GroqService groqService;
  final ItemProvider itemProvider;

  late final stt.SpeechToText _speechToText;
  late final FlutterTts _flutterTts;

  late final VoiceConversation _conversation;
  bool _isInitialized = false;
  String _lastRecognizedWords = '';
  Future<String>? _activeListeningSession;

  VoiceAssistantService({
    required this.groqService,
    required this.itemProvider,
  }) {
    _conversation = VoiceConversation(groqService: groqService, itemProvider: itemProvider);
    _speechToText = stt.SpeechToText();
    _flutterTts = FlutterTts();
  }

  /// Initialize the voice assistant
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final availableTts = await _flutterTts.getLanguages;
      if (availableTts == null || (availableTts as List).isEmpty) {
        throw Exception('TTS not available');
      }

      _flutterTts.setLanguage('pt-PT');

      // Initialize speech recognition once
      final speechAvailable = await _speechToText.initialize(
        onStatus: _onSpeechStatus,
      );

      if (!speechAvailable) {
        throw Exception('Speech recognition not available');
      }

      _isInitialized = true;
    } catch (e) {
      throw Exception('Failed to initialize voice assistant: $e');
    }
  }

  void _onSpeechStatus(String status) {
    if ((status == 'done' || status == 'notListening') &&
        _activeListeningSession != null) {
      _lastRecognizedWords = _speechToText.lastRecognizedWords;
    }
  }

  /// Listen until speech recognition produces a final result or times out.
  Future<String> startListening() async {
    if (!_isInitialized) {
      throw Exception('Voice assistant not initialized');
    }

    if (_activeListeningSession != null) {
      return _activeListeningSession!;
    }

    _lastRecognizedWords = '';

    final listeningSession = _listenForSpeech();
    _activeListeningSession = listeningSession;

    try {
      return await listeningSession;
    } finally {
      if (identical(_activeListeningSession, listeningSession)) {
        _activeListeningSession = null;
      }
    }
  }

  Future<String> _listenForSpeech() async {
    try {
      var speechStarted = false;

      await _speechToText.listen(
        onResult: (result) {
          _lastRecognizedWords = result.recognizedWords;
          if (!speechStarted && result.recognizedWords.trim().isNotEmpty) {
            speechStarted = true;
            _speechToText.changePauseFor(_speechPauseTimeout);
          }
        },
        listenOptions: stt.SpeechListenOptions(
          listenFor: _maximumListenDuration,
          pauseFor: _initialPauseTimeout,
          partialResults: true,
          cancelOnError: false,
          onDevice: false,
        ),
      );

      while (_speechToText.isListening) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      return _lastRecognizedWords;
    } catch (e) {
      throw Exception('Failed to start listening: $e');
    }
  }

  Future<String> processVoiceInput(String userMessage) => _conversation.process(userMessage);

  /// Convert text to speech and play it
  Future<void> speakResponse(String text) async {
    try {
      await _flutterTts.speak(text);
    } catch (e) {
      throw Exception('Failed to speak response: $e');
    }
  }

  /// Reset conversation history
  void resetConversation() {
    _conversation.reset();
  }

  /// Dispose resources
  void dispose() {
    _speechToText.cancel();
    _flutterTts.stop();
  }
}

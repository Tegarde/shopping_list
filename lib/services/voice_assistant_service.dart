import 'dart:convert';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:shopping_list/providers/items_provider.dart';
import 'package:shopping_list/services/groq_service.dart';
import 'package:shopping_list/services/voice_tool_handler.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class VoiceAssistantService {
  static const _initialPauseTimeout = Duration(seconds: 5);
  static const _speechPauseTimeout = Duration(seconds: 2);
  static const _maximumListenDuration = Duration(seconds: 10);

  final GroqService groqService;
  final ItemProvider itemProvider;

  late final stt.SpeechToText _speechToText;
  late final FlutterTts _flutterTts;

  List<Map<String, dynamic>> _conversationHistory = [];
  bool _isInitialized = false;
  String _lastRecognizedWords = '';
  Future<String>? _activeListeningSession;

  VoiceAssistantService({
    required this.groqService,
    required this.itemProvider,
  }) {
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
        listenFor: _maximumListenDuration,
        pauseFor: _initialPauseTimeout,
        listenOptions: stt.SpeechListenOptions(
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

  /// Process the user's voice input and handle tool calling
  Future<String> processVoiceInput(String userMessage) async {
    try {
      // Load fresh items before processing
      await itemProvider.loadItems();

      // Add user message to history
      _conversationHistory.add({'role': 'user', 'content': userMessage});

      // Process the message with tool calling loop
      String finalResponse = '';
      int maxIterations = 10; // Prevent infinite loops
      int iteration = 0;

      while (iteration < maxIterations) {
        iteration++;

        // Call Groq with tool schema
        final response = await groqService.processVoiceAssistantRequest(
          userMessage: iteration == 1 ? userMessage : null,
          tools: VoiceToolHandler.getTools(),
          conversationHistory: _conversationHistory,
        );

        // If there's a text response and no tool calls, we're done
        if (response.textResponse != null && response.toolCalls.isEmpty) {
          finalResponse = response.textResponse!;
          _conversationHistory.add({
            'role': 'assistant',
            'content': finalResponse,
          });
          break;
        }

        if (response.toolCalls.isNotEmpty) {
          // Record the assistant tool call request in history so the model can continue from it.
          _conversationHistory.add({
            'role': 'assistant',
            'content': response.textResponse ?? '',
            'tool_calls': response.rawToolCalls
                .map(
                  (toolCall) => {
                    'id': toolCall.id,
                    'type': toolCall.type,
                    'function': {
                      'name': toolCall.function.name,
                      'arguments': toolCall.function.arguments,
                    },
                  },
                )
                .toList(),
          });

          // Reload items before tool execution
          await itemProvider.loadItems();
          final allItems = itemProvider.getItems();

          final toolHandler = VoiceToolHandler(
            items: allItems,
            onUpdateItem: (item) async {
              await itemProvider.updateItem(item);
              await itemProvider.loadItems();
            },
          );

          final toolResults = <Map<String, dynamic>>[];

          for (var index = 0; index < response.toolCalls.length; index++) {
            final toolCall = response.toolCalls[index];
            final rawToolCall = response.rawToolCalls[index];
            final toolCallObj = ToolCall.fromJson(toolCall);
            final result = await toolHandler.executeTool(toolCallObj);
            toolResults.add(result.toJson());

            final toolResultText = result.success
                ? jsonEncode(result.result)
                : result.error ?? 'Tool execution failed';

            _conversationHistory.add({
              'role': 'tool',
              'content': toolResultText,
              'tool_call_id': rawToolCall.id,
              'name': rawToolCall.function.name,
            });
          }

          // Continue the conversation after executing tool calls.
          continue;
        }

        if (response.textResponse != null) {
          finalResponse = response.textResponse!;
          _conversationHistory.add({
            'role': 'assistant',
            'content': finalResponse,
          });
          break;
        }
      }

      return finalResponse;
    } catch (e) {
      throw Exception('Failed to process voice input: $e');
    }
  }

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
    _conversationHistory = [];
  }

  /// Dispose resources
  void dispose() {
    _speechToText.cancel();
    _flutterTts.stop();
  }
}

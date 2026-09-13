import 'dart:convert';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:shopping_list/providers/items_provider.dart';
import 'package:shopping_list/services/groq_service.dart';
import 'package:shopping_list/services/voice_tool_handler.dart';
import 'package:shopping_list/utils/speech_example_config.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:speech_to_text/speech_to_text.dart';

class VoiceAssistantService {
  static const _silenceTimeout = Duration(seconds: 2);

  SpeechExampleConfig currentOptions = SpeechExampleConfig(
    options: SpeechListenOptions(
      listenMode: ListenMode.confirmation,
      onDevice: false,
      cancelOnError: true,
      partialResults: true,
      autoPunctuation: true,
      enableHapticFeedback: true,
    ),
    localeId: "",
    pauseFor: 3,
    listenFor: 30,
    debugLogging: false,
    logEvents: false,
  );

  final GroqService groqService;
  final ItemProvider itemProvider;

  late final stt.SpeechToText _speechToText;
  late final FlutterTts _flutterTts;

  List<Map<String, dynamic>> _conversationHistory = [];
  bool _isInitialized = false;
  bool _isListening = false;
  String _lastRecognizedWords = '';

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
        onError: _onSpeechError,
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
    _isListening = status == 'listening';
  }

  void _onSpeechError(dynamic error) {
    print('Speech recognition error: $error');
  }

  /// Start listening to user's voice with continuous recognition
  Future<void> startListening(Function(String) onResult) async {
    if (!_isInitialized) {
      throw Exception('Voice assistant not initialized');
    }

    if (_isListening) return;

    try {
      _lastRecognizedWords = '';

      await _speechToText.listen(
        onResult: (result) {
          _lastRecognizedWords = result.recognizedWords;
          if (result.finalResult) {
            onResult(_lastRecognizedWords);
          }
        },
        listenOptions: currentOptions.options,
        listenFor: const Duration(seconds: 30), // Maximum listening time
        pauseFor: _silenceTimeout,
        partialResults: true, // Get partial results for better responsiveness
        cancelOnError: false, // Don't cancel on recoverable errors
        onDevice: false, // Use cloud-based recognition for better accuracy
      );
    } catch (e) {
      throw Exception('Failed to start listening: $e');
    }
  }

  /// Stop listening and return the final transcribed text
  Future<String> stopListening() async {
    if (!_isListening) return _lastRecognizedWords;

    await _speechToText.stop();
    // No artificial delay needed - speech recognition stops immediately
    return _lastRecognizedWords;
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

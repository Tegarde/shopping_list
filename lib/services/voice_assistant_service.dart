import 'package:flutter_tts/flutter_tts.dart';
import 'package:shopping_list/providers/items_provider.dart';
import 'package:shopping_list/services/groq_service.dart';
import 'package:shopping_list/services/voice_tool_handler.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class VoiceAssistantService {
  final GroqService groqService;
  final ItemProvider itemProvider;

  late final stt.SpeechToText _speechToText;
  late final FlutterTts _flutterTts;

  List<Map<String, dynamic>> _conversationHistory = [];
  bool _isInitialized = false;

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

      _flutterTts.setLanguage('pt-BR'); // Portuguese

      _isInitialized = true;
    } catch (e) {
      throw Exception('Failed to initialize voice assistant: $e');
    }
  }

  /// Start listening to user's voice
  Future<String?> startListening() async {
    if (!_isInitialized) {
      throw Exception('Voice assistant not initialized');
    }

    try {
      final available = await _speechToText.initialize(
        onStatus: (status) {},
        onError: (error) {},
      );

      if (!available) {
        throw Exception('Speech recognition not available');
      }

      String? result;
      _speechToText.listen(
        onResult: (recognitionResult) {
          result = recognitionResult.recognizedWords;
        },
      );

      return result;
    } catch (e) {
      throw Exception('Failed to start listening: $e');
    }
  }

  /// Stop listening and return transcribed text
  Future<String> stopListening() async {
    _speechToText.stop();
    await Future.delayed(const Duration(milliseconds: 500));
    return _speechToText.lastRecognizedWords;
  }

  /// Process the user's voice input and handle tool calling
  Future<String> processVoiceInput(String userMessage) async {
    try {
      // Load fresh items before processing
      await itemProvider.loadItems();

      // Add user message to history
      _conversationHistory.add({
        'role': 'user',
        'content': userMessage,
      });

      // Process the message with tool calling loop
      String finalResponse = '';
      int maxIterations = 10; // Prevent infinite loops
      int iteration = 0;

      while (iteration < maxIterations) {
        iteration++;

        // Call Groq with tool schema
        final response = await groqService.processVoiceAssistantRequest(
          userMessage: iteration == 1 ? userMessage : 'Please continue',
          tools: VoiceToolHandler.getToolsSchema(),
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

        // Execute tool calls
        if (response.toolCalls.isNotEmpty) {
          // Reload items before tool execution
          await itemProvider.loadItems();
          
          // Get the current items using the public getter
          final allItems = itemProvider.getItems();

          // Create tool handler with current items
          final toolHandler = VoiceToolHandler(
            items: allItems,
            onUpdateItem: (item) async {
              await itemProvider.updateItem(item);
              await itemProvider.loadItems();
            },
          );

          final toolResults = <Map<String, dynamic>>[];

          for (final toolCall in response.toolCalls) {
            final toolCallObj = ToolCall.fromJson(toolCall);
            final result = await toolHandler.executeTool(toolCallObj);
            toolResults.add(result.toJson());
          }

          // Add tool results to conversation history
          _conversationHistory.add({
            'role': 'assistant',
            'content': 'Executing tools: ${response.toolCalls.map((tc) => tc['name']).join(', ')}',
            'tool_calls': response.toolCalls,
          });

          _conversationHistory.add({
            'role': 'user',
            'content': 'Tool results: ${toolResults.map((tr) => '${tr['tool_name']}: ${tr['result']}').join(', ')}',
            'tool_results': toolResults,
          });
        } else if (response.textResponse != null) {
          // Text response without tool calls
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

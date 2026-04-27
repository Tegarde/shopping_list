import 'dart:convert';
import 'package:dart_openai/dart_openai.dart';
import 'package:shopping_list/models/item.dart';
import 'package:shopping_list/models/layout.dart';

const apiKey = String.fromEnvironment('GROQ_API_KEY');

class ToolCallResponse {
  final String? textResponse;
  final List<Map<String, dynamic>> toolCalls;
  final List<OpenAIResponseToolCall> rawToolCalls;
  final bool hasMoreSteps;

  ToolCallResponse({
    this.textResponse,
    required this.toolCalls,
    required this.rawToolCalls,
    required this.hasMoreSteps,
  });
}

class GroqService {
  GroqService() {
    if (apiKey.isEmpty) {
      throw Exception('GROQ_API_KEY not found in environment variables');
    }

    OpenAI.apiKey = apiKey;
    OpenAI.baseUrl = 'https://api.groq.com/openai';
    OpenAI.requestsTimeOut = const Duration(seconds: 60);
  }

  /// Processes voice assistant requests with tool calling support
  Future<ToolCallResponse> processVoiceAssistantRequest({
    required String? userMessage,
    required List<OpenAIToolModel> tools,
    required List<Map<String, dynamic>> conversationHistory,
  }) async {
    try {
      final systemPrompt = _buildVoiceAssistantSystemPrompt();

      final messages = _buildMessages(userMessage, conversationHistory, systemPrompt);

      final chatCompletion = await OpenAI.instance.chat.create(
        model: 'openai/gpt-oss-20b',
        messages: messages,
        temperature: 0.7,
        maxTokens: 2048,
        tools: tools,
        toolChoice: 'auto',
      );

      final assistantMessage = chatCompletion.choices.first.message;
      final textContent = assistantMessage.content
              ?.map((item) => item.text)
              .where((text) => text != null && text.isNotEmpty)
              .join(' ') ??
          '';

      final rawToolCalls = assistantMessage.toolCalls ?? [];
      final parsedToolCalls = rawToolCalls.map((toolCall) {
        return {
          'id': toolCall.id,
          'name': toolCall.function.name,
          'type': toolCall.type,
          'arguments': _parseToolArguments(toolCall.function.arguments),
        };
      }).toList();

      return ToolCallResponse(
        textResponse: parsedToolCalls.isEmpty ? textContent : null,
        toolCalls: parsedToolCalls,
        rawToolCalls: rawToolCalls,
        hasMoreSteps: parsedToolCalls.isNotEmpty,
      );
    } catch (e) {
      throw Exception('Failed to process voice assistant request: $e');
    }
  }

  String _buildVoiceAssistantSystemPrompt() {
    return '''You are a helpful voice shopping assistant. Your role is to help users manage their shopping inventory by interpreting voice commands and executing the necessary actions.

Available tools:
1. search_items - Find items in the inventory by name or partial match
2. update_item - Update item quantities in the inventory

WORKFLOW:
1. First, search for the item using search_items to get its current quantities
2. If you need to modify quantities, call update_item with the new values
3. You can call the same tool multiple times (e.g., search for banana, search for carrot, then update both)
4. After executing tools, provide a natural response to the user

Use the tool schema supplied by the API. Do not emit custom tags like <tool_call>. If a tool is required, return a structured tool call using the API's tool_calls mechanism and do not try to embed the tool call as raw text.

Be specific and helpful. If the user speaks portuguese, assume it's Portugal's dialect and respond accordingly. Never use emojis, or any markdown, just text. Confirm actions with the user. If an item is not found, suggest similar items or ask for clarification.''';
  }

  dynamic _parseToolArguments(dynamic arguments) {
    if (arguments == null) return null;
    if (arguments is String) {
      try {
        return jsonDecode(arguments);
      } catch (_) {
        return arguments;
      }
    }
    if (arguments is Map<String, dynamic>) {
      return arguments;
    }
    if (arguments is Map) {
      return Map<String, dynamic>.from(arguments);
    }
    return arguments;
  }

  List<OpenAIChatCompletionChoiceMessageModel> _buildMessages(
    String? userMessage,
    List<Map<String, dynamic>> conversationHistory,
    String systemPrompt,
  ) {
    final messages = <OpenAIChatCompletionChoiceMessageModel>[
      OpenAIChatCompletionChoiceMessageModel(
        role: OpenAIChatMessageRole.system,
        content: [
          OpenAIChatCompletionChoiceMessageContentItemModel.text(
            systemPrompt,
          ),
        ],
      ),
      ...conversationHistory.map(_convertHistoryMessage),
    ];

    if (userMessage != null && userMessage.isNotEmpty) {
      messages.add(
        OpenAIChatCompletionChoiceMessageModel(
          role: OpenAIChatMessageRole.user,
          content: [
            OpenAIChatCompletionChoiceMessageContentItemModel.text(userMessage),
          ],
        ),
      );
    }

    return messages;
  }

  OpenAIChatCompletionChoiceMessageModel _convertHistoryMessage(
      Map<String, dynamic> msg) {
    final role = msg['role'] == 'user'
        ? OpenAIChatMessageRole.user
        : msg['role'] == 'assistant'
            ? OpenAIChatMessageRole.assistant
            : OpenAIChatMessageRole.tool;

    final content = msg['content'] != null
        ? [
            OpenAIChatCompletionChoiceMessageContentItemModel.text(
              msg['content'] as String,
            ),
          ]
        : null;

    final toolCallsRaw = msg['tool_calls'] as List<dynamic>?;
    if (role == OpenAIChatMessageRole.assistant && toolCallsRaw != null) {
      final toolCalls = toolCallsRaw
          .cast<Map<String, dynamic>>()
          .map(OpenAIResponseToolCall.fromMap)
          .toList();

      return OpenAIChatCompletionChoiceMessageModel(
        role: role,
        content: content,
        toolCalls: toolCalls,
      );
    }

    final toolCallId = msg['tool_call_id'] as String?;
    if (role == OpenAIChatMessageRole.tool && toolCallId != null) {
      return RequestFunctionMessage(
        role: role,
        content: content,
        toolCallId: toolCallId,
      );
    }

    return OpenAIChatCompletionChoiceMessageModel(
      role: role,
      content: content,
    );
  }

  /// Sorts shopping list items according to market layout using Groq
  Future<List<Item>> sortItems({
    required List<Item> items,
    required Layout layout,
  }) async {
    try {
      final prompt = _buildPrompt(items, layout);
      final response = await _callGroq(prompt);
      return _parseResponse(response, items);
    } catch (e) {
      throw Exception('Failed to sort items with Groq: $e');
    }
  }

  String _buildPrompt(List<Item> items, Layout layout) {
    final itemsList = items
        .map((item) {
          return '- ${item.name} (Category: ${item.category.name})';
        })
        .join('\n');

    final layoutDescription = layout.aisles
        .map((aisle) {
          return '${aisle.name}: ${aisle.categories.join(', ')}';
        })
        .join('\n');

    return '''You are a grocery shopping assistant. Sort the shopping list items by their position in the market layout.

SHOPPING LIST:
$itemsList

MARKET LAYOUT (in order):
$layoutDescription

Based on the market layout order, return the shopping list sorted in the order you would encounter items while shopping through the market.

Return ONLY a JSON array with this exact format:
["item name 1", "item name 2", "item name 3"]

Rules:
- Return only item names in shopping order
- Item names must match exactly from the shopping list
- Sort items based on which aisle they appear in the layout (in order from first to last aisle)''';
  }

  Future<String> _callGroq(String prompt) async {
    final chatCompletion = await OpenAI.instance.chat.create(
      model: 'openai/gpt-oss-20b',
      messages: [
        OpenAIChatCompletionChoiceMessageModel(
          role: OpenAIChatMessageRole.user,
          content: [
            OpenAIChatCompletionChoiceMessageContentItemModel.text(prompt),
          ],
        ),
      ],
      temperature: 0.3,
      maxTokens: 2048,
    );

    return chatCompletion.choices.first.message.content!.first.text ?? '';
  }

  List<Item> _parseResponse(String response, List<Item> items) {
    try {
      // Extract JSON array from the response
      final jsonMatch = RegExp(r'\[[\s\S]*\]').firstMatch(response);
      if (jsonMatch == null) {
        throw Exception('No JSON array found in Groq response');
      }

      final jsonString = jsonMatch.group(0)!;
      final sortedNames = List<String>.from(jsonDecode(jsonString));

      // Reorder items based on the sorted names
      final result = <Item>[];
      for (final name in sortedNames) {
        final item = items.firstWhere(
          (item) => item.name.toLowerCase() == name.toLowerCase(),
          orElse: () =>
              throw Exception('Item "$name" not found in shopping list'),
        );
        result.add(item);
      }

      return result;
    } catch (e) {
      throw Exception('Failed to parse Groq response: $e\nResponse: $response');
    }
  }
}

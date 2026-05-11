import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:dart_openai/dart_openai.dart';
import 'package:shopping_list/models/item.dart';
import 'package:shopping_list/models/layout.dart';
import 'package:shopping_list/services/voice_tool_handler.dart';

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

  /// Processes voice assistant requests with tool calling support using direct HTTP
  Future<ToolCallResponse> processVoiceAssistantRequest({
    required String? userMessage,
    required List<OpenAIToolModel> tools,
    required List<Map<String, dynamic>> conversationHistory,
  }) async {
    try {
      final systemPrompt = _buildVoiceAssistantSystemPrompt();

      final messages = _buildMessagesForHttp(userMessage, conversationHistory, systemPrompt);
      final toolsSchema = VoiceToolHandler.getToolsSchema();

      final requestBody = {
        'model': 'openai/gpt-oss-20b',
        'messages': messages,
        'temperature': 0.7,
        'max_tokens': 2048,
        'tools': toolsSchema,
        'tool_choice': 'auto',
      };

      final response = await http.post(
        Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode != 200) {
        throw Exception('Groq API error: ${response.statusCode} - ${response.body}');
      }

      final responseData = jsonDecode(response.body);
      final choice = responseData['choices'][0];
      final message = choice['message'];

      final textContent = message['content'] ?? '';

      final rawToolCalls = message['tool_calls'] as List<dynamic>? ?? [];
      final parsedToolCalls = rawToolCalls.map((toolCall) {
        return {
          'id': toolCall['id'],
          'name': toolCall['function']['name'],
          'type': toolCall['type'],
          'arguments': _parseToolArguments(toolCall['function']['arguments']),
        };
      }).toList();

      // Convert raw tool calls back to OpenAIResponseToolCall objects for compatibility
      final openaiToolCalls = rawToolCalls.map((toolCall) {
        return OpenAIResponseToolCall.fromMap(toolCall);
      }).toList();

      return ToolCallResponse(
        textResponse: parsedToolCalls.isEmpty ? textContent : null,
        toolCalls: parsedToolCalls,
        rawToolCalls: openaiToolCalls,
        hasMoreSteps: parsedToolCalls.isNotEmpty,
      );
    } catch (e) {
      throw Exception('Failed to process voice assistant request: $e');
    }
  }

  String _buildVoiceAssistantSystemPrompt() {
    return '''Você é um assistente de compras útil por voz. O seu papel é gerir o inventário de compras do utilizador interpretando comandos de voz e executando as ações necessárias.

Ferramentas disponíveis:

1. search_items - Procurar itens no inventário por nome ou correspondência parcial
2. update_item - Atualizar a quantidade disponível de um item

FLUXO DE TRABALHO:

1. Procure o item usando search_items para obter o nome do item e a quantidade disponível
2. Se necessário, atualize a quantidade usando update_item com o deslocamento de quantidade
3. Pode chamar as ferramentas várias vezes conforme necessário
4. Após a execução da ferramenta, responda de forma breve e clara

REGRAS:

- Mantenha as respostas curtas, diretas e precisas
- O update_item atualiza apenas a quantidade disponível usando um deslocamento de quantidade
- Exemplos: para remover 2 bananas, use o nome " Bananas\ e o deslocamento \-2\
- Não confirme ações desnecessariamente. Se o utilizador pedir uma atualização, execute-a sem confirmação
- Se um item não for encontrado, sugira itens semelhantes ou peça um esclarecimento breve
- Responda sempre em Português Europeu
- Não use emojis ou markdown

Sempre priorize a clareza e a brevidade.''';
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

  List<Map<String, dynamic>> _buildMessagesForHttp(
    String? userMessage,
    List<Map<String, dynamic>> conversationHistory,
    String systemPrompt,
  ) {
    final messages = <Map<String, dynamic>>[
      {
        'role': 'system',
        'content': systemPrompt,
      },
      ...conversationHistory.map(_convertHistoryMessageForHttp),
    ];

    if (userMessage != null && userMessage.isNotEmpty) {
      messages.add({
        'role': 'user',
        'content': userMessage,
      });
    }

    return messages;
  }

  Map<String, dynamic> _convertHistoryMessageForHttp(Map<String, dynamic> msg) {
    final role = msg['role'];
    final content = msg['content'] as String?;
    final toolCalls = msg['tool_calls'] as List<dynamic>?;
    final toolCallId = msg['tool_call_id'] as String?;
    final name = msg['name'] as String?;

    if (role == 'assistant' && toolCalls != null) {
      return {
        'role': role,
        'content': content,
        'tool_calls': toolCalls,
      };
    }

    if (role == 'tool' && toolCallId != null) {
      return {
        'role': role,
        'content': content,
        'tool_call_id': toolCallId,
        'name': name,
      };
    }

    return {
      'role': role,
      'content': content,
    };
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


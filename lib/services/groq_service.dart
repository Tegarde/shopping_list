import 'dart:convert';
import 'package:dart_openai/dart_openai.dart';
import 'package:shopping_list/models/item.dart';
import 'package:shopping_list/models/layout.dart';

const apiKey = String.fromEnvironment('GROQ_API_KEY');

class GroqService {
  GroqService() {
    
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('GROQ_API_KEY not found in environment variables');
    }

    OpenAI.apiKey = apiKey;
    OpenAI.baseUrl = 'https://api.groq.com/openai';
    OpenAI.requestsTimeOut = const Duration(seconds: 60);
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

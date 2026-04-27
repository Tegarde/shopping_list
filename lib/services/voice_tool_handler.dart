import 'package:dart_openai/dart_openai.dart';
import 'package:shopping_list/models/item.dart';

/// Represents a tool call from Groq
class ToolCall {
  final String name;
  final Map<String, dynamic> arguments;

  ToolCall({required this.name, required this.arguments});

  factory ToolCall.fromJson(Map<String, dynamic> json) {
    return ToolCall(
      name: json['name'] as String,
      arguments: json['arguments'] as Map<String, dynamic>,
    );
  }
}

/// Represents the result of a tool execution
class ToolResult {
  final String toolName;
  final dynamic result;
  final bool success;
  final String? error;

  ToolResult({
    required this.toolName,
    required this.result,
    required this.success,
    this.error,
  });

  Map<String, dynamic> toJson() {
    return {
      'tool_name': toolName,
      'result': result,
      'success': success,
      if (error != null) 'error': error,
    };
  }
}

typedef UpdateItemCallback = Future<void> Function(Item item);

class VoiceToolHandler {
  final List<Item> items;
  final UpdateItemCallback onUpdateItem;

  VoiceToolHandler({required this.items, required this.onUpdateItem});

  /// Executes a tool call and returns the result
  Future<ToolResult> executeTool(ToolCall toolCall) async {
    try {
      switch (toolCall.name) {
        case 'search_items':
          return await _handleSearchItems(toolCall.arguments);
        case 'update_item':
          return await _handleUpdateItem(toolCall.arguments);
        default:
          return ToolResult(
            toolName: toolCall.name,
            result: null,
            success: false,
            error: 'Unknown tool: ${toolCall.name}',
          );
      }
    } catch (e) {
      return ToolResult(
        toolName: toolCall.name,
        result: null,
        success: false,
        error: 'Error executing tool: $e',
      );
    }
  }

  /// Searches for items matching a query
  Future<ToolResult> _handleSearchItems(Map<String, dynamic> arguments) async {
    final query = arguments['query'] as String?;
    if (query == null || query.isEmpty) {
      return ToolResult(
        toolName: 'search_items',
        result: null,
        success: false,
        error: 'Query parameter is required',
      );
    }

    final matchingItems = items
        .where((item) => item.name.toLowerCase().contains(query.toLowerCase()))
        .toList();

    if (matchingItems.isEmpty) {
      return ToolResult(
        toolName: 'search_items',
        result: null,
        success: false,
        error: 'No items found matching "$query"',
      );
    }

    // Return the first match with all quantities
    final item = matchingItems.first;
    final result = {
      'name': item.name,
      'quantity': item.availableQuantity,
      'quantity_bought': item.neededQuantity,
      'quantity_used': item.thresholdQuantity,
    };

    return ToolResult(toolName: 'search_items', result: result, success: true);
  }

  /// Updates an item with new quantities
  Future<ToolResult> _handleUpdateItem(Map<String, dynamic> arguments) async {
    final name = arguments['name'] as String?;
    final quantities = arguments['quantities'] as Map<String, dynamic>?;

    if (name == null || name.isEmpty) {
      return ToolResult(
        toolName: 'update_item',
        result: null,
        success: false,
        error: 'Name parameter is required',
      );
    }

    if (quantities == null) {
      return ToolResult(
        toolName: 'update_item',
        result: null,
        success: false,
        error: 'Quantities parameter is required',
      );
    }

    final itemIndex = items.indexWhere(
      (item) => item.name.toLowerCase() == name.toLowerCase(),
    );

    if (itemIndex == -1) {
      return ToolResult(
        toolName: 'update_item',
        result: null,
        success: false,
        error: 'Item "$name" not found',
      );
    }

    try {
      final item = items[itemIndex];
      final updatedItem = Item(
        id: item.id,
        name: item.name,
        category: item.category,
        availableQuantity:
            (quantities['quantity'] as num?)?.toDouble() ??
            item.availableQuantity,
        neededQuantity:
            (quantities['quantity_bought'] as num?)?.toDouble() ??
            item.neededQuantity,
        thresholdQuantity:
            (quantities['quantity_used'] as num?)?.toDouble() ??
            item.thresholdQuantity,
      );

      await onUpdateItem(updatedItem);

      final result = {
        'name': updatedItem.name,
        'quantity': updatedItem.availableQuantity,
        'quantity_threshold': updatedItem.neededQuantity,
        'maximum_quantity': updatedItem.thresholdQuantity,
      };

      return ToolResult(toolName: 'update_item', result: result, success: true);
    } catch (e) {
      return ToolResult(
        toolName: 'update_item',
        result: null,
        success: false,
        error: 'Failed to update item: $e',
      );
    }
  }

  static List<OpenAIToolModel> getTools() {
    final searchTool = OpenAIToolModel(
      type: 'function',
      function: OpenAIFunctionModel.withParameters(
        name: 'search_items',
        description: 'Search for items in the inventory by name or partial match',
        parameters: [
          OpenAIFunctionProperty.string(
            name: 'query',
            description:
                'The search query for finding items (e.g., "banana", "carrot")',
            isRequired: true,
          ),
        ],
      ),
    );
    final updateTool = OpenAIToolModel(
      type: 'function',
      function: OpenAIFunctionModel.withParameters(
        name: 'update_item',
        description: 'Update an item\'s quantities in the inventory',
        parameters: [
          OpenAIFunctionProperty.string(
            name: 'name',
            description: 'The name of the item to update',
            isRequired: true,
          ),
          OpenAIFunctionProperty.object(
            name: 'quantities',
            description: 'Quantity fields for the item',
            isRequired: true,
            properties: [
              OpenAIFunctionProperty.number(
                name: 'quantity',
                description: 'The available quantity of the item',
                isRequired: true,
              ),
              OpenAIFunctionProperty.number(
                name: 'quantity_bought',
                description: 'The quantity needed to buy',
                isRequired: true,
              ),
              OpenAIFunctionProperty.number(
                name: 'quantity_used',
                description: 'The threshold quantity',
                isRequired: true,
              ),
            ],
          ),
        ],
      ),
    );
    return [searchTool, updateTool];
  }
  
  /// Gets the tools schema for Groq
  static List<Map<String, dynamic>> getToolsSchema() {
    
    return [
      {
        'type': 'function',
        'function': {
          'name': 'search_items',
          'description':
              'Search for items in the inventory by name or partial match',
          'parameters': {
            'type': 'object',
            'properties': {
              'query': {
                'type': 'string',
                'description':
                    'The search query for finding items (e.g., "banana", "carrot")',
              },
            },
            'required': ['query'],
          },
        },
      },
      {
        'type': 'function',
        'function': {
          'name': 'update_item',
          'description': 'Update an item\'s quantities in the inventory',
          'parameters': {
            'type': 'object',
            'properties': {
              'name': {
                'type': 'string',
                'description': 'The name of the item to update',
              },
              'quantities': {
                'type': 'object',
                'properties': {
                  'quantity': {
                    'type': 'number',
                    'description': 'The available quantity of the item',
                  },
                  'quantity_threshold': {
                    'type': 'number',
                    'description': 'The minimum quantity a user has before they need to buy more',
                  },
                  'maximum_quantity': {
                    'type': 'number',
                    'description': 'The maximum quantity a user wants to have after a purchase',
                  },
                },
                'required': ['quantity', 'quantity_threshold', 'maximum_quantity'],
              },
            },
            'required': ['name', 'quantities'],
          },
        },
      },
    ];
  }
}

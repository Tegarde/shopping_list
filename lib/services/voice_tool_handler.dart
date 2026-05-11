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

    // Return all matching items with only itemName and availableQuantity
    final results = matchingItems.map((item) => {
      'itemName': item.name,
      'availableQuantity': item.availableQuantity,
    }).toList();

    return ToolResult(toolName: 'search_items', result: results, success: true);
  }

  /// Updates an item with a quantity offset
  Future<ToolResult> _handleUpdateItem(Map<String, dynamic> arguments) async {
    final name = arguments['name'] as String?;
    final quantityOffset = arguments['quantityOffset'] as num?;

    if (name == null || name.isEmpty) {
      return ToolResult(
        toolName: 'update_item',
        result: null,
        success: false,
        error: 'Name parameter is required',
      );
    }

    if (quantityOffset == null) {
      return ToolResult(
        toolName: 'update_item',
        result: null,
        success: false,
        error: 'QuantityOffset parameter is required',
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
      final newQuantity = item.availableQuantity + quantityOffset.toDouble();
      
      final updatedItem = Item(
        id: item.id,
        name: item.name,
        category: item.category,
        availableQuantity: newQuantity,
        neededQuantity: item.neededQuantity,
        thresholdQuantity: item.thresholdQuantity,
      );

      await onUpdateItem(updatedItem);

      final result = {
        'itemName': updatedItem.name,
        'availableQuantity': updatedItem.availableQuantity,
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
        description: 'Update an item\'s available quantity in the inventory by providing a quantity offset',
        parameters: [
          OpenAIFunctionProperty.string(
            name: 'name',
            description: 'The name of the item to update',
            isRequired: true,
          ),
          OpenAIFunctionProperty.number(
            name: 'quantityOffset',
            description: 'The quantity offset to apply (positive to add, negative to remove)',
            isRequired: true,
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
          'description': 'Update an item\'s available quantity in the inventory by providing a quantity offset',
          'parameters': {
            'type': 'object',
            'properties': {
              'name': {
                'type': 'string',
                'description': 'The name of the item to update',
              },
              'quantityOffset': {
                'type': 'number',
                'description': 'The quantity offset to apply (positive to add, negative to remove)',
              },
            },
            'required': ['name', 'quantityOffset'],
          },
        },
      },
    ];
  }
}

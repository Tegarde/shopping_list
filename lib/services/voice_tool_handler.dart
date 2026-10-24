import 'package:shopping_list/models/item.dart';
import 'package:shopping_list/models/item_change.dart';
import 'package:shopping_list/providers/items_provider.dart';
import 'package:shopping_list/utils/quantity.dart';

class ToolCall {
  final String name;
  final Map<String, dynamic> arguments;
  ToolCall({required this.name, required this.arguments});
}

class ToolResult {
  final String toolName;
  final dynamic result;
  final bool success;
  final String? error;
  final String? confirmation;
  ToolResult({required this.toolName, this.result, required this.success,
    this.error, this.confirmation});

  Map<String, dynamic> toJson() => {
    'tool_name': toolName, 'success': success,
    if (result != null) 'result': result,
    if (error != null) 'error': error,
  };
}

/// Resolves products locally; only the provider can commit stock changes.
class VoiceToolHandler {
  final ItemProvider itemProvider;
  UndoableItemAction? _lastAction;
  VoiceToolHandler({required this.itemProvider});

  void reset() => _lastAction = null;

  static String normalize(String value) {
    var text = value.trim().toLowerCase();
    const groups = {'a': 'áàâãä', 'e': 'éèêë', 'i': 'íìîï',
      'o': 'óòôõö', 'u': 'úùûü', 'c': 'ç'};
    for (final entry in groups.entries) {
      for (final accent in entry.value.split('')) {
        text = text.replaceAll(accent, entry.key);
      }
    }
    return text.replaceAll(RegExp(r'\s+'), ' ');
  }

  Map<String, dynamic> _describe(Item item) => {
    'id': item.id, 'name': item.name, 'category': item.category.title,
    'availableQuantity': item.availableQuantity,
    'neededQuantity': item.neededQuantity,
    'thresholdQuantity': item.thresholdQuantity,
    'quantityToBuy': item.quantityToBuy, 'needsRestock': item.needsRestock,
  };

  List<Item> _matches(String query) {
    final normalized = normalize(query);
    return itemProvider.getItems()
        .where((item) => normalize(item.name).contains(normalized)).toList();
  }

  Item _resolve(Map<String, dynamic> arguments) {
    final id = arguments['id'];
    if (id is String && id.isNotEmpty) {
      final matches = itemProvider.getItems().where((item) => item.id == id);
      if (matches.length == 1) return matches.single;
      throw StateError('Produto indisponível. Usa list_items para consultar os artigos atuais.');
    }
    final name = arguments['name'];
    if (name is! String || name.trim().isEmpty) {
      throw ArgumentError('Indica o nome do produto.');
    }
    final candidates = _matches(name);
    final exact = candidates.where((item) => normalize(item.name) == normalize(name)).toList();
    final matches = exact.isNotEmpty ? exact : candidates;
    if (matches.isEmpty) {
      throw StateError('Produto não encontrado. Usa list_items antes de concluir que não existe.');
    }
    if (matches.length != 1) {
      throw StateError('Produto ambíguo. Pergunta qual destes: ${matches.map((item) => item.name).join(', ')}.');
    }
    return matches.single;
  }

  /// Canonical keys also catch repeats that switch from a name to an ID.
  String? mutationKey(ToolCall call) {
    if (call.name == 'undo_last_change') return 'undo_last_change';
    if (call.name != 'adjust_stock' && call.name != 'set_stock') return null;
    try {
      final item = _resolve(call.arguments);
      final key = call.name == 'adjust_stock' ? 'delta' : 'quantity';
      final value = _quantity(call.arguments, key);
      return '${call.name}:${item.id}:$value';
    } catch (_) {
      return null;
    }
  }

  double _quantity(Map<String, dynamic> args, String key) {
    final value = args[key];
    if (value is! num || !value.isFinite) {
      throw ArgumentError('$key deve ser um número finito.');
    }
    return value.toDouble();
  }

  Future<ToolResult> executeTool(ToolCall call) async {
    try {
      final args = call.arguments;
      switch (call.name) {
        case 'search_items':
          final query = args['query'];
          if (query is! String || query.trim().isEmpty) {
            throw ArgumentError('Indica o texto a pesquisar.');
          }
          final matches = _matches(query);
          return ToolResult(toolName: call.name, success: true, result: {
            'items': matches.map(_describe).toList(),
            if (matches.isEmpty) 'hint': 'Usa list_items para procurar nomes alternativos no inventário completo.',
          });
        case 'list_items':
          return ToolResult(toolName: call.name, success: true,
            result: {'items': itemProvider.getItems().map(_describe).toList()});
        case 'get_shopping_list':
          return ToolResult(toolName: call.name, success: true, result: {
            'items': itemProvider.getItems().where((item) => item.needsRestock)
                .map(_describe).toList(),
          });
        case 'adjust_stock':
        case 'set_stock':
          final item = _resolve(args);
          if (item.id == null) throw StateError('Produto indisponível.');
          final quantity = _quantity(args, call.name == 'adjust_stock' ? 'delta' : 'quantity');
          final action = call.name == 'adjust_stock'
              ? await itemProvider.adjustStock(item.id!, quantity)
              : await itemProvider.setStock(item.id!, quantity);
          _lastAction = action;
          final updated = action.change.after!;
          return ToolResult(toolName: call.name, success: true,
            result: _describe(updated),
            confirmation: '${updated.name}: stock atualizado para ${formatQuantity(updated.availableQuantity)}.');
        case 'undo_last_change':
          final action = _lastAction;
          if (action == null) throw StateError('Não há nenhuma alteração por voz para desfazer.');
          await action.undo();
          _lastAction = null;
          final id = action.change.before!.id;
          final item = itemProvider.getItems().firstWhere((item) => item.id == id);
          return ToolResult(toolName: call.name, success: true, result: _describe(item),
            confirmation: 'Última alteração desfeita. ${item.name}: stock ${formatQuantity(item.availableQuantity)}.');
        default:
          throw ArgumentError('Ferramenta desconhecida: ${call.name}.');
      }
    } catch (e) {
      return ToolResult(toolName: call.name, success: false, error: e.toString());
    }
  }

  static List<Map<String, dynamic>> getToolsSchema() {
    Map<String, dynamic> tool(String name, String description,
        Map<String, dynamic> properties, List<String> required) => {
      'type': 'function', 'function': {
        'name': name, 'description': description,
        'parameters': {'type': 'object', 'properties': properties,
          'required': required, 'additionalProperties': false},
      },
    };
    const name = {'type': 'string', 'description': 'Nome do produto dito pelo utilizador ou devolvido pelas ferramentas.'};
    const id = {'type': 'string', 'description': 'ID exato obtido das ferramentas. Nunca inventar.'};
    const finishTurn = {'type': 'boolean', 'description': 'true APENAS se esta chamada conclui TODAS as ações do pedido. false se ainda faltam produtos, consultas ou ações.'};
    return [
      tool('search_items', 'Pesquisar artigos por nome parcial, ignorando acentos.',
        {'query': {'type': 'string'}}, ['query']),
      tool('list_items', 'Obter TODOS os artigos do inventário, incluindo stock zero. Usar quando a pesquisa falha ou para descobrir o nome correto.', {}, []),
      tool('get_shopping_list', 'Consultar produtos que precisam de reposição e quantidades a comprar, com as mesmas regras da aplicação.', {}, []),
      tool('adjust_stock', 'Adicionar ou retirar stock de um produto existente. Resolve o nome localmente: não é preciso pesquisar primeiro. delta positivo para compras, negativo para consumo.',
        {'name': name, 'id': id, 'delta': {'type': 'number'}, 'finish_turn': finishTurn}, ['name', 'delta', 'finish_turn']),
      tool('set_stock', 'Definir o stock absoluto de um produto existente: tenho três leites. Não usar para incrementar.',
        {'name': name, 'id': id, 'quantity': {'type': 'number', 'minimum': 0}, 'finish_turn': finishTurn}, ['name', 'quantity', 'finish_turn']),
      tool('undo_last_change', 'Desfazer apenas a última alteração de stock feita por voz nesta sessão.',
        {'finish_turn': finishTurn}, ['finish_turn']),
    ];
  }
}

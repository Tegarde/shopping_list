import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shopping_list/models/category.dart';
import 'package:shopping_list/models/item.dart';
import 'package:shopping_list/providers/items_provider.dart';
import 'package:shopping_list/services/groq_service.dart';
import 'package:shopping_list/services/voice_conversation.dart';
import 'package:shopping_list/services/voice_tool_handler.dart';

Item product(String id, String name, double stock) => Item(
  id: id, name: name, category: Category.defaults[1],
  availableQuantity: stock, neededQuantity: 6, thresholdQuantity: 2,
);

class Inventory extends ItemProvider {
  Inventory(List<Item> items) { state = items; }
  bool failWrites = false;
  String session = 'user';
  void Function()? beforeTransaction;
  int writes = 0;
  @override
  Object? get mutationScope => session;
  @override
  Future<void> loadItems() async {}
  @override
  Future<void> transactItem(String id, Item? Function(Item?) transform) async {
    beforeTransaction?.call();
    beforeTransaction = null;
    if (failWrites) throw StateError('offline');
    final item = transform(state.where((item) => item.id == id).firstOrNull);
    state = [for (final current in state) if (current.id != id) current,
      if (item != null) item];
    writes++;
  }
  void replace(List<Item> items) => state = items;
}

ToolCall call(String name, [Map<String, dynamic> args = const {}]) =>
    ToolCall(name: name, arguments: args);

Map<String, dynamic> modelCall(String id, String name, Map<String, dynamic> args) => {
  'id': id, 'type': 'function',
  'function': {'name': name, 'arguments': jsonEncode(args)},
};

class Model {
  final List<Map<String, dynamic>> requests = [];
  final List<Object> responses;
  late final GroqService service;
  Model(this.responses) {
    service = GroqService(apiKey: 'test', client: MockClient((request) async {
      requests.add(jsonDecode(request.body) as Map<String, dynamic>);
      final response = responses.removeAt(0);
      if (response is Exception) throw response;
      return http.Response(jsonEncode({'choices': [{'message': response}]}), 200);
    }));
  }
}

void main() {
  test('direct adjustment uses one model request and sends user message once', () async {
    final inventory = Inventory([product('b', 'Bananas', 5)]);
    final model = Model([{'tool_calls': [modelCall('1', 'adjust_stock', {
      'name': 'banana', 'delta': -2, 'finish_turn': true,
    })]}]);
    final voice = VoiceConversation(groqService: model.service, itemProvider: inventory);
    expect(await voice.process('Retira duas bananas'), contains('3'));
    expect(inventory.getItems().single.availableQuantity, 3);
    expect(model.requests, hasLength(1));
    final messages = model.requests.single['messages'] as List;
    expect(messages.where((message) => message['role'] == 'user'), hasLength(1));
    expect(inventory.writes, 1);
  });

  test('stock changes read current transaction value and preserve metadata', () async {
    final inventory = Inventory([product('b', 'Bananas', 5)]);
    inventory.beforeTransaction = () => inventory.replace([product('b', 'Bananas', 8)]);
    final handler = VoiceToolHandler(itemProvider: inventory);
    final result = await handler.executeTool(call('adjust_stock', {'name': 'banana', 'delta': -2}));
    expect(result.success, isTrue);
    expect(inventory.getItems().single.availableQuantity, 6);
    expect(inventory.getItems().single.neededQuantity, 6);
    expect(inventory.getItems().single.thresholdQuantity, 2);
  });

  test('negative stock, invalid numbers and failed writes never commit', () async {
    final inventory = Inventory([product('b', 'Bananas', 1)]);
    final handler = VoiceToolHandler(itemProvider: inventory);
    for (final quantity in [-2, double.nan, double.infinity, '2', 0]) {
      expect((await handler.executeTool(call('adjust_stock', {
        'name': 'banana', 'delta': quantity,
      }))).success, isFalse);
    }
    for (final quantity in [-1, double.nan, double.infinity]) {
      expect((await handler.executeTool(call('set_stock', {
        'name': 'banana', 'quantity': quantity,
      }))).success, isFalse);
    }
    inventory.failWrites = true;
    expect((await handler.executeTool(call('adjust_stock', {'name': 'banana', 'delta': 1}))).success, isFalse);
    expect(inventory.getItems().single.availableQuantity, 1);
    expect(inventory.writes, 0);
  });

  test('absolute stock and undo use the shared transaction operations', () async {
    final inventory = Inventory([product('b', 'Bananas', 5)]);
    final handler = VoiceToolHandler(itemProvider: inventory);
    expect((await handler.executeTool(call('set_stock', {'name': 'banana', 'quantity': 2}))).success, isTrue);
    expect(inventory.getItems().single.availableQuantity, 2);
    await inventory.adjustStock('b', 1);
    expect((await handler.executeTool(call('undo_last_change'))).success, isTrue);
    expect(inventory.getItems().single.availableQuantity, 6);
    expect((await handler.executeTool(call('undo_last_change'))).success, isFalse);
  });

  test('failed undo can be retried and never creates negative stock', () async {
    final inventory = Inventory([product('b', 'Bananas', 0)]);
    final handler = VoiceToolHandler(itemProvider: inventory);
    await handler.executeTool(call('adjust_stock', {'name': 'banana', 'delta': 2}));
    await inventory.adjustStock('b', -2);
    expect((await handler.executeTool(call('undo_last_change'))).success, isFalse);
    await inventory.adjustStock('b', 2);
    expect((await handler.executeTool(call('undo_last_change'))).success, isTrue);
    expect(inventory.getItems().single.availableQuantity, 0);
  });

  test('ambiguous names and duplicate exact names require clarification', () async {
    final inventory = Inventory([product('a', 'Leite inteiro', 2), product('b', 'Leite magro', 3)]);
    final handler = VoiceToolHandler(itemProvider: inventory);
    var result = await handler.executeTool(call('adjust_stock', {'name': 'leite', 'delta': -1}));
    expect(result.success, isFalse);
    expect(result.error, contains('ambíguo'));
    inventory.replace([product('a', 'Leite', 2), product('b', 'Leite', 3)]);
    result = await handler.executeTool(call('set_stock', {'name': 'leite', 'quantity': 0}));
    expect(result.success, isFalse);
    expect(inventory.writes, 0);
  });

  test('search handles accents, inventory includes zero stock and shopping respects thresholds', () async {
    final inventory = Inventory([product('a', 'Maçãs', 0), product('b', 'Bananas', 4)]);
    final handler = VoiceToolHandler(itemProvider: inventory);
    final search = await handler.executeTool(call('search_items', {'query': 'MACAS'}));
    expect(search.result['items'], hasLength(1));
    final all = await handler.executeTool(call('list_items'));
    expect(all.result['items'], hasLength(2));
    final shopping = await handler.executeTool(call('get_shopping_list'));
    expect(shopping.result['items'], hasLength(1));
    expect(shopping.result['items'][0]['quantityToBuy'], 6);
  });

  test('model can fall back to full inventory after an empty search', () async {
    final inventory = Inventory([product('a', 'Maçãs', 2)]);
    final model = Model([
      {'tool_calls': [modelCall('1', 'search_items', {'query': 'peras'})]},
      {'tool_calls': [modelCall('2', 'list_items', {})]},
      {'content': 'Não encontrei peras. Tens maçãs.'},
    ]);
    final voice = VoiceConversation(groqService: model.service, itemProvider: inventory);
    expect(await voice.process('Quantas peras tenho?'), contains('maçãs'));
    final messages = model.requests.last['messages'] as List;
    final result = jsonDecode(messages.last['content']);
    expect(result['result']['items'][0]['name'], 'Maçãs');
    expect(inventory.writes, 0);
  });

  test('multi-product commands continue and repeated mutations are applied once', () async {
    final inventory = Inventory([product('a', 'Maçãs', 5), product('b', 'Bananas', 5)]);
    final model = Model([
      {'tool_calls': [modelCall('1', 'adjust_stock', {'name': 'macas', 'delta': -1, 'finish_turn': false})]},
      {'tool_calls': [
        modelCall('2', 'adjust_stock', {'id': 'a', 'name': 'Maçãs', 'delta': -1, 'finish_turn': false}),
        modelCall('3', 'adjust_stock', {'name': 'Bananas', 'delta': -2, 'finish_turn': true}),
      ]},
    ]);
    final voice = VoiceConversation(groqService: model.service, itemProvider: inventory);
    final result = await voice.process('Retira uma maçã e duas bananas');
    expect(result, contains('Maçãs'));
    expect(result, contains('Bananas'));
    expect(inventory.writes, 2);
    expect(inventory.getItems().firstWhere((item) => item.id == 'a').availableQuantity, 4);
    expect(inventory.getItems().firstWhere((item) => item.id == 'b').availableQuantity, 3);
  });

  test('network failure after a committed mutation reports what was saved', () async {
    final inventory = Inventory([product('b', 'Bananas', 5)]);
    final model = Model([
      {'tool_calls': [modelCall('1', 'adjust_stock', {'name': 'banana', 'delta': -2, 'finish_turn': false})]},
      Exception('timeout'),
      {'content': 'Tens três bananas.'},
    ]);
    final voice = VoiceConversation(groqService: model.service, itemProvider: inventory);
    final result = await voice.process('Retira duas bananas e consulta as maçãs');
    expect(result, contains('3'));
    expect(result, contains('ficaram guardadas'));
    expect(inventory.writes, 1);
    await voice.process('Quantas bananas tenho?');
    final messages = model.requests.last['messages'] as List;
    expect(messages.where((message) => message['role'] == 'tool'), isEmpty);
  });

  test('empty input makes no request; a new session clears history and undo', () async {
    final inventory = Inventory([product('b', 'Bananas', 5)]);
    final model = Model([
      {'tool_calls': [modelCall('1', 'adjust_stock', {'name': 'banana', 'delta': -1, 'finish_turn': true})]},
      {'tool_calls': [modelCall('2', 'undo_last_change', {'finish_turn': true})]},
      {'content': 'Não há alterações nesta sessão para desfazer.'},
    ]);
    final voice = VoiceConversation(groqService: model.service, itemProvider: inventory);
    await voice.process(' ');
    expect(model.requests, isEmpty);
    await voice.process('Retira uma banana');
    inventory.session = 'new-user';
    await voice.process('Desfaz');
    expect(inventory.writes, 1);
    expect((model.requests[1]['messages'] as List).where((message) => message['role'] == 'user'), hasLength(1));
  });
  test('malformed tool arguments cause no write and allow a clarification', () async {
    final inventory = Inventory([product('b', 'Bananas', 5)]);
    final model = Model([
      {'tool_calls': [{'id': '1', 'type': 'function', 'function': {
        'name': 'adjust_stock', 'arguments': '{invalid JSON',
      }}]},
      {'content': 'Não percebi a quantidade. Quantas bananas? '},
    ]);
    final voice = VoiceConversation(groqService: model.service, itemProvider: inventory);
    expect(await voice.process('Retira bananas'), contains('quantidade'));
    expect(inventory.writes, 0);
  });

  test('loop limit returns a useful answer without replaying a mutation', () async {
    final inventory = Inventory([product('b', 'Bananas', 5)]);
    final model = Model(List.generate(8, (index) => {
      'tool_calls': [modelCall('$index', 'adjust_stock', {
        'name': 'banana', 'delta': -1, 'finish_turn': false,
      })],
    }));
    final voice = VoiceConversation(groqService: model.service, itemProvider: inventory);
    final result = await voice.process('Retira uma banana e consulta outros artigos');
    expect(result, contains('4'));
    expect(result, contains('Não consegui concluir'));
    expect(inventory.writes, 1);
    expect(model.requests, hasLength(8));
  });

  test('deduplication is per turn and history retains complete tool exchanges', () async {
    final inventory = Inventory([product('b', 'Bananas', 20)]);
    final model = Model(List.generate(9, (index) => {
      'tool_calls': [modelCall('$index', 'adjust_stock', {
        'name': 'banana', 'delta': -1, 'finish_turn': true,
      })],
    }));
    final voice = VoiceConversation(groqService: model.service, itemProvider: inventory);
    for (var index = 0; index < 9; index++) {
      await voice.process('Retira uma banana');
    }
    expect(inventory.writes, 9);
    final messages = model.requests.last['messages'] as List;
    expect(messages.where((message) => message['role'] == 'user'), hasLength(7));
    final toolIds = messages.where((message) => message['role'] == 'tool')
        .map((message) => message['tool_call_id']).toSet();
    final callIds = messages.where((message) => message['tool_calls'] != null)
        .expand((message) => message['tool_calls'] as List)
        .map((call) => call['id']).toSet();
    expect(toolIds, callIds);
  });

}

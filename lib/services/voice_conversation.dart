import 'dart:convert';

import 'package:shopping_list/providers/items_provider.dart';
import 'package:shopping_list/services/groq_service.dart';
import 'package:shopping_list/services/voice_tool_handler.dart';

/// Tool orchestration without microphone/TTS dependencies, also used in tests.
class VoiceConversation {
  final GroqService groqService;
  final ItemProvider itemProvider;
  late final VoiceToolHandler _handler;
  final List<List<Map<String, dynamic>>> _turns = [];
  Object? _scope;
  bool _busy = false;

  VoiceConversation({required this.groqService, required this.itemProvider}) {
    _handler = VoiceToolHandler(itemProvider: itemProvider);
    _scope = itemProvider.inventoryScope;
  }

  void reset() {
    _turns.clear();
    _handler.reset();
    _scope = itemProvider.inventoryScope;
  }

  Future<String> process(String input) async {
    if (_busy) throw StateError('Já existe um comando de voz em processamento.');
    if (input.trim().isEmpty) return 'Não percebi o comando. Tenta novamente.';
    _busy = true;
    if (_scope != itemProvider.inventoryScope) reset();
    final scope = itemProvider.inventoryScope;
    final turn = <Map<String, dynamic>>[
      {'role': 'user', 'content': input.trim()},
    ];
    final confirmations = <String>[];
    final applied = <String, ToolResult>{};
    var reply = '';

    void checkScope() {
      if (scope != itemProvider.inventoryScope) {
        throw StateError('A sessão mudou. Repete o pedido na sessão atual.');
      }
    }

    try {
      await itemProvider.loadItems();
      checkScope();
      for (var iteration = 0; iteration < 8; iteration++) {
        final response = await groqService.processVoiceAssistantRequest(
          conversationHistory: [
            for (final previous in _turns) ...previous,
            ...turn,
          ],
        );
        checkScope();
        if (response.toolCalls.isEmpty) {
          reply = response.textResponse?.trim() ?? '';
          if (reply.isEmpty) reply = 'Não consegui interpretar o pedido. Tenta reformular.';
          break;
        }

        turn.add({
          'role': 'assistant',
          'content': response.textResponse,
          'tool_calls': response.toolCalls.map((call) => {
            'id': call['id'], 'type': 'function',
            'function': {'name': call['name'], 'arguments': jsonEncode(call['arguments'])},
          }).toList(),
        });
        final results = <ToolResult>[];
        for (final call in response.toolCalls) {
          checkScope();
          final name = call['name'] as String;
          final rawArgs = call['arguments'];
          ToolResult result;
          if (rawArgs is! Map<String, dynamic>) {
            result = ToolResult(toolName: name, success: false,
                error: 'Argumentos inválidos: é necessário um objeto JSON.');
          } else {
            // Same mutation repeated by the model within this turn is not applied twice.
            final key = _handler.mutationKey(ToolCall(name: name, arguments: rawArgs));
            final cached = key == null ? null : applied[key];
            if (cached != null) {
              result = ToolResult(toolName: name, success: true,
                  result: {'alreadyApplied': true, 'committedResult': cached.result});
            } else {
              result = await _handler.executeTool(ToolCall(name: name, arguments: rawArgs));
              if (result.success && key != null) applied[key] = result;
              if (result.confirmation != null) confirmations.add(result.confirmation!);
            }
          }
          checkScope();
          results.add(result);
          turn.add({'role': 'tool', 'tool_call_id': call['id'],
            'name': name, 'content': jsonEncode(result.toJson())});
        }
        final lastArgs = response.toolCalls.last['arguments'];
        if (results.every((result) => result.success) &&
            results.every((result) => _isMutation(result.toolName)) &&
            lastArgs is Map && lastArgs['finish_turn'] == true) {
          reply = confirmations.join(' ');
          break;
        }
      }
      if (reply.isEmpty) {
        reply = '${confirmations.join(' ')} Não consegui concluir o restante pedido. Não repeti alterações já efetuadas.'.trim();
      }
      turn.add({'role': 'assistant', 'content': reply});
      _turns.add(turn);
      // Trim whole turns, never orphaning tool calls or their results.
      if (_turns.length > 6) _turns.removeAt(0);
      return reply;
    } catch (_) {
      if (scope != itemProvider.inventoryScope) {
        reset();
        return 'A sessão mudou. Repete o pedido na sessão atual.';
      }
      // Discard unfinished protocol messages, but preserve confirmed outcomes.
      reply = '${confirmations.join(' ')} Não consegui concluir o pedido. ${confirmations.isEmpty ? 'Tenta novamente.' : 'As alterações indicadas ficaram guardadas; pede apenas o que falta.'}'.trim();
      _turns.add([
        {'role': 'user', 'content': input.trim()},
        {'role': 'assistant', 'content': reply},
      ]);
      if (_turns.length > 6) _turns.removeAt(0);
      return reply;
    } finally {
      _busy = false;
    }
  }

  static bool _isMutation(String name) =>
      const {'adjust_stock', 'set_stock', 'undo_last_change'}.contains(name);
}

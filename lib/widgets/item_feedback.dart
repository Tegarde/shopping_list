import 'package:flutter/material.dart';
import 'package:shopping_list/models/item_change.dart';

void showItemFeedback(
  ScaffoldMessengerState messenger,
  String message,
  UndoableItemAction action,
) {
  if (!messenger.mounted) return;
  messenger.clearSnackBars();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 8),
      action: SnackBarAction(
        label: 'Desfazer',
        onPressed: () => _undo(messenger, action),
      ),
    ),
  );
}

Future<void> _undo(
  ScaffoldMessengerState messenger,
  UndoableItemAction action,
) async {
  try {
    await action.undo();
    if (!messenger.mounted) return;
    messenger.clearSnackBars();
    messenger.showSnackBar(const SnackBar(content: Text('Ação desfeita.')));
  } catch (_) {
    if (!messenger.mounted) return;
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: const Text(
          'Não foi possível desfazer. Verifica a ligação ou se o produto foi alterado entretanto.',
        ),
        action: SnackBarAction(
          label: 'Tentar novamente',
          onPressed: () => _undo(messenger, action),
        ),
      ),
    );
  }
}

import 'item.dart';

/// The committed values are captured inside the transaction, including retries.
class ItemChange {
  const ItemChange({
    required this.before,
    required this.after,
    this.stockOnly = false,
  });
  final Item? before;
  final Item? after;
  final bool stockOnly;

  Item? undoFrom(Item? current) {
    if (stockOnly) {
      if (current == null || before == null || after == null) {
        throw StateError('Produto indisponível.');
      }
      final quantity =
          current.availableQuantity -
          (after!.availableQuantity - before!.availableQuantity);
      if (!quantity.isFinite || quantity < -0.000000001) {
        throw StateError('O stock já foi consumido.');
      }
      return current.copyWith(availableQuantity: quantity < 0 ? 0 : quantity);
    }
    if (!_sameItem(current, after)) {
      throw StateError('O produto foi alterado entretanto.');
    }
    return before;
  }

  static bool _sameItem(Item? a, Item? b) {
    if (a == null || b == null) return a == b;
    return a.id == b.id &&
        a.name == b.name &&
        a.category.name == b.category.name &&
        a.availableQuantity == b.availableQuantity &&
        a.neededQuantity == b.neededQuantity &&
        a.thresholdQuantity == b.thresholdQuantity;
  }
}

class UndoableItemAction {
  UndoableItemAction(this.change, this._undo);
  final ItemChange change;
  final Future<void> Function() _undo;
  bool _used = false;
  bool _running = false;

  Future<void> undo() async {
    if (_used || _running) return;
    _running = true;
    try {
      await _undo();
      _used = true;
    } finally {
      _running = false;
    }
  }
}

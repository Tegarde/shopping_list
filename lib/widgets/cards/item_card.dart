import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/models/item.dart';
import 'package:shopping_list/models/item_change.dart';
import 'package:shopping_list/providers/items_provider.dart';
import 'package:shopping_list/utils/quantity.dart';
import 'package:shopping_list/widgets/item_feedback.dart';

class ItemCard extends ConsumerStatefulWidget {
  const ItemCard({
    required this.item,
    required this.isInShoppingList,
    super.key,
  });
  final Item item;
  final bool isInShoppingList;
  @override
  ConsumerState<ItemCard> createState() => _ItemCardState();
}

class _ItemCardState extends ConsumerState<ItemCard> {
  late final _purchaseController = TextEditingController(
    text: formatQuantity(widget.item.quantityToBuy),
  );
  bool _isUpdating = false;

  @override
  void didUpdateWidget(covariant ItemCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isUpdating &&
        _purchaseController.text ==
            formatQuantity(oldWidget.item.quantityToBuy)) {
      _purchaseController.text = formatQuantity(widget.item.quantityToBuy);
    }
  }

  @override
  void dispose() {
    _purchaseController.dispose();
    super.dispose();
  }

  Future<void> _addToInventory() async {
    final quantity = parseQuantity(_purchaseController.text);
    if (quantity == null || quantity <= 0 || _isUpdating) return;
    await _performAction('purchase', quantity: quantity);
  }

  Future<void> _performAction(String operation, {double? quantity}) async {
    if (_isUpdating || widget.item.id == null) return;
    final item = widget.item;
    final notifier = ref.read(itemProvider.notifier);
    // Capture feedback before the card leaves the shopping list after a purchase.
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isUpdating = true);
    try {
      final UndoableItemAction action;
      String message;
      if (operation == 'purchase') {
        action = await notifier.purchaseItem(item.id!, quantity!);
        message =
            '${item.name}: ${formatQuantity(quantity)} adicionado ao inventário.';
      } else if (operation == 'consume') {
        action = await notifier.consumeItem(item.id!);
        final consumed =
            action.change.before!.availableQuantity -
            action.change.after!.availableQuantity;
        message = '${item.name}: consumido ${formatQuantity(consumed)}.';
      } else {
        action = await notifier.deleteItemWithUndo(item.id!);
        message = '${item.name}: produto apagado.';
      }
      if (mounted && operation == 'purchase') {
        _purchaseController.text = formatQuantity(
          action.change.after!.quantityToBuy,
        );
      }
      showItemFeedback(messenger, message, action);
    } catch (_) {
      if (messenger.mounted) {
        messenger.clearSnackBars();
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Não foi possível guardar a alteração. Tenta novamente.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final item = widget.item;
    if (!widget.isInShoppingList) {
      final amount = item.availableQuantity.clamp(0.0, 1.0);
      return Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: colors.primaryContainer,
                    child: Icon(item.category.icon, color: colors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${formatQuantity(item.availableQuantity)} disponíveis',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Mais opções para ${item.name}',
                    enabled: !_isUpdating,
                    onSelected: (_) => _performAction('delete'),
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          'Apagar produto',
                          style: TextStyle(color: colors.error),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 4,
                children: [
                  Text(
                    'Mínimo: ${formatQuantity(item.thresholdQuantity)}',
                    style: theme.textTheme.bodySmall,
                  ),
                  Text(
                    'Objetivo: ${formatQuantity(item.neededQuantity)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: amount > 0 && !_isUpdating
                    ? () => _performAction('consume')
                    : null,
                icon: _isUpdating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.remove_circle_outline),
                label: Text(
                  'Consumir ${formatQuantity(amount > 0 ? amount : 1)}',
                ),
              ),
            ],
          ),
        ),
      );
    }
    final quantity = parseQuantity(_purchaseController.text) ?? 0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: colors.secondaryContainer,
                  child: Icon(
                    item.category.icon,
                    color: colors.onSecondaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        item.category.title,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                Text(
                  'Disponível: ${formatQuantity(item.availableQuantity)}',
                  style: theme.textTheme.bodyMedium,
                ),
                Text(
                  'Objetivo: ${formatQuantity(item.neededQuantity)}',
                  style: theme.textTheme.bodyMedium,
                ),
                Text(
                  'Comprar: ${formatQuantity(item.quantityToBuy)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final field = TextField(
                  controller: _purchaseController,
                  enabled: !_isUpdating,
                  onChanged: (_) => setState(() {}),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _addToInventory(),
                  decoration: const InputDecoration(
                    labelText: 'Quantidade a comprar',
                    hintText: 'Ex.: 1,5',
                  ),
                );
                final button = FilledButton.icon(
                  onPressed: quantity > 0 && !_isUpdating
                      ? _addToInventory
                      : null,
                  icon: _isUpdating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add_shopping_cart, size: 20),
                  label: Text(_isUpdating ? 'A guardar…' : 'Adicionar'),
                );
                if (constraints.maxWidth < 300 ||
                    MediaQuery.textScalerOf(context).scale(1) > 1.3) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [field, const SizedBox(height: 12), button],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: field),
                    const SizedBox(width: 12),
                    button,
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

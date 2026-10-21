import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/models/item.dart';
import 'package:shopping_list/providers/items_provider.dart';
import 'package:shopping_list/utils/quantity.dart';

class ItemCard extends ConsumerStatefulWidget {
  const ItemCard({
    required this.item,
    required this.isInShoppingList,
    required this.onInteraction,
    super.key,
  });
  final Item item;
  final bool isInShoppingList;
  final VoidCallback onInteraction;
  @override
  ConsumerState<ItemCard> createState() => _ItemCardState();
}

class _ItemCardState extends ConsumerState<ItemCard> {
  final _purchaseController = TextEditingController();
  bool _isUpdating = false;
  @override
  void dispose() {
    _purchaseController.dispose();
    super.dispose();
  }

  Future<void> _addToInventory() async {
    final quantity = parseQuantity(_purchaseController.text);
    if (quantity == null || quantity <= 0 || _isUpdating) return;
    final item = widget.item;
    setState(() => _isUpdating = true);
    try {
      await ref
          .read(itemProvider.notifier)
          .updateItem(
            Item(
              id: item.id,
              name: item.name,
              category: item.category,
              availableQuantity: item.availableQuantity + quantity,
              neededQuantity: item.neededQuantity,
              thresholdQuantity: item.thresholdQuantity,
            ),
          );
      if (!mounted) return;
      _purchaseController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${item.name}: ${formatQuantity(quantity)} adicionado ao inventário.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível guardar a compra. Tenta novamente.'),
        ),
      );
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
      return Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: CircleAvatar(
            backgroundColor: colors.primaryContainer,
            child: Icon(item.category.icon, color: colors.primary),
          ),
          title: Text(
            item.name,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            '${formatQuantity(item.availableQuantity)} disponíveis',
          ),
          trailing: IconButton(
            tooltip: 'Apagar ${item.name}',
            onPressed: widget.onInteraction,
            icon: Icon(Icons.delete_outline, color: colors.error),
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
                  'Necessário: ${formatQuantity(item.neededQuantity)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.secondary,
                    fontWeight: FontWeight.w600,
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
                    labelText: 'Quantidade',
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

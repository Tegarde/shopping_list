import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/models/item.dart';
import 'package:shopping_list/providers/items_provider.dart';

class ItemCard extends ConsumerStatefulWidget {
  const ItemCard({
    required this.item,
    required this.isInShoppingList,
    required this.onInteraction,
    super.key,
  });

  final Item item;
  final bool isInShoppingList;
  final Function() onInteraction;

  @override
  ConsumerState<ItemCard> createState() => _ItemCardState();
}

class _ItemCardState extends ConsumerState<ItemCard> {
  late final TextEditingController _purchaseController;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _purchaseController = TextEditingController();
    _purchaseController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _purchaseController.dispose();
    super.dispose();
  }

  double get _purchaseQuantity {
    final text = _purchaseController.text.replaceAll(',', '.');
    return double.tryParse(text) ?? 0.0;
  }

  Future<void> _addToInventory(BuildContext context) async {
    final quantityToAdd = _purchaseQuantity;
    if (quantityToAdd <= 0) {
      return;
    }

    setState(() => _isUpdating = true);

    final updatedItem = Item(
      id: widget.item.id,
      name: widget.item.name,
      category: widget.item.category,
      availableQuantity: widget.item.availableQuantity + quantityToAdd,
      neededQuantity: widget.item.neededQuantity,
      thresholdQuantity: widget.item.thresholdQuantity,
    );

    await ref.read(itemProvider.notifier).updateItem(updatedItem);

    if (!mounted) return;

    _purchaseController.clear();
    setState(() => _isUpdating = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Adicionado ${quantityToAdd.toStringAsFixed(1)} unidades a ${widget.item.name}.',
        ),
      ),
    );
  }

  Widget _buildAvailableQuantityBadge(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Icon(
          Icons.shopping_bag,
          color: Theme.of(context).primaryColor,
          size: 24,
        ),
        title: Text(
          widget.item.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${widget.item.availableQuantity.toStringAsFixed(1)} disponível',
          style: TextStyle(color: Colors.grey[600]),
        ),
        trailing: IconButton(
          onPressed: widget.onInteraction,
          icon: Icon(
            Icons.remove_circle,
            color: Theme.of(context).primaryColor,
            size: 32,
          ),
        ),
      ),
    );
  }

  Widget _buildShoppingListBadge(BuildContext context) {
    final difference = widget.item.neededQuantity - widget.item.availableQuantity;
    final isBuyButtonEnabled = _purchaseQuantity > 0 && !_isUpdating;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber, color: Colors.orange[600], size: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.item.name,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.orange[100],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${widget.item.availableQuantity.toStringAsFixed(1)}/${widget.item.neededQuantity.toStringAsFixed(1)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange[700],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: SizedBox(
                    height: 34,
                    child: TextField(
                      controller: _purchaseController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        hintText: '0.0',
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 1,
                  child: SizedBox(
                    height: 34,
                    child: ElevatedButton(
                      onPressed: isBuyButtonEnabled
                          ? () => _addToInventory(context)
                          : null,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(34),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child: _isUpdating
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text(
                              'Add',
                              style: TextStyle(fontSize: 14),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return widget.isInShoppingList
        ? _buildShoppingListBadge(context)
        : _buildAvailableQuantityBadge(context);
  }
}

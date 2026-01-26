import 'package:flutter/material.dart';
import 'package:shopping_list/models/item.dart';

class ItemCard extends StatelessWidget {
  const ItemCard({
    required this.item,
    required this.isInShoppingList,
    required this.onInteraction,
    super.key,
  });

  final Item item;

  final bool isInShoppingList;

  final Function() onInteraction;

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
          item.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${item.availableQuantity.toStringAsFixed(1)} disponível',
          style: TextStyle(color: Colors.grey[600]),
        ),
        trailing: IconButton(
          onPressed: onInteraction,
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
    final difference = item.neededQuantity - item.availableQuantity;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(Icons.warning_amber, color: Colors.orange[600], size: 28),
        title: Text(
          item.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          'Faltam ${difference.toStringAsFixed(1)} unidades',
          style: TextStyle(color: Colors.grey[600]),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.orange[100],
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '${item.availableQuantity.toStringAsFixed(1)}/${item.neededQuantity.toStringAsFixed(1)}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.orange[700],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return isInShoppingList
        ? _buildShoppingListBadge(context)
        : _buildAvailableQuantityBadge(context);
  }
}

import 'package:flutter/material.dart';
import 'package:shopping_list/models/item.dart';
import 'item_card.dart';
import 'package:shopping_list/widgets/animated_reveal.dart';

class ShoppingListCard extends StatefulWidget {
  const ShoppingListCard({super.key, required this.lowStockItems});
  final List<Item> lowStockItems;
  @override
  State<ShoppingListCard> createState() => _ShoppingListCardState();
}

class _ShoppingListCardState extends State<ShoppingListCard> {
  bool _isExpanded = true;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final count = widget.lowStockItems.length;
    // Share the actual body constraints, including keyboard resizing.
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: Material(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(18),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              leading: Icon(
                Icons.shopping_basket_outlined,
                color: colors.onPrimaryContainer,
                size: 30,
              ),
              title: Text(
                '$count ${count == 1 ? 'produto para comprar' : 'produtos para comprar'}',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: colors.onPrimaryContainer,
                ),
              ),
              subtitle: const Text('Adiciona as compras ao inventário.'),
              trailing: AnimatedRotation(
                turns: _isExpanded ? .5 : 0,
                duration: AnimatedReveal.durationOf(context),
                curve: Curves.easeInOutCubic,
                child: const Icon(Icons.expand_more),
              ),
              onTap: () {
                if (_isExpanded) FocusScope.of(context).unfocus();
                setState(() => _isExpanded = !_isExpanded);
              },
            ),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => Align(
              alignment: Alignment.topCenter,
              child: AnimatedReveal(
                key: const ValueKey('shopping-list-reveal'),
                expanded: _isExpanded,
                child: SizedBox(
                  height: constraints.maxHeight,
                  child: ListView.separated(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                    itemCount: count,
                    separatorBuilder: (_, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = widget.lowStockItems[index];
                      return ItemCard(
                        key: ValueKey(item.id ?? item.name),
                        item: item,
                        isInShoppingList: true,
                        onInteraction: () {},
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

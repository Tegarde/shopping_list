import 'package:flutter/material.dart';
import 'package:shopping_list/models/item.dart';
import 'item_card.dart';

class ShoppingListCard extends StatefulWidget {
  const ShoppingListCard({super.key, required this.lowStockItems});

  final List<Item> lowStockItems;

  @override
  State<ShoppingListCard> createState() => _ShoppingListCardState();
}

class _ShoppingListCardState extends State<ShoppingListCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final itemCount = widget.lowStockItems.length;
    final itemLabel = itemCount == 1 ? 'item em falta' : 'itens em falta';
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOutCubic,
      margin: EdgeInsets.symmetric(
        horizontal: _isExpanded ? 0 : 12,
        vertical: 8,
      ),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(_isExpanded ? 0 : 16),
        border: _isExpanded
            ? null
            : Border.all(color: colors.outlineVariant.withOpacity(0.5)),
        boxShadow: _isExpanded
            ? null
            : [
                BoxShadow(
                  color: colors.shadow.withOpacity(0.12),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
      ),
      child: ExpansionTile(
        expansionAnimationStyle: AnimationStyle(
          duration: const Duration(milliseconds: 450),
          reverseDuration: const Duration(milliseconds: 350),
          curve: Curves.easeInOutCubic,
          reverseCurve: Curves.easeInCubic,
        ),
        onExpansionChanged: (isExpanded) {
          setState(() => _isExpanded = isExpanded);
        },
        tilePadding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        childrenPadding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
        shape: const RoundedRectangleBorder(),
        collapsedShape: const RoundedRectangleBorder(),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.shopping_cart_outlined,
            color: colors.onPrimaryContainer,
          ),
        ),
        title: Text(
          '$itemCount $itemLabel',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.onSurface,
          ),
        ),
        children: [
          AnimatedOpacity(
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeInOut,
            opacity: _isExpanded ? 1 : 0,
            child: AnimatedSlide(
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeInOutCubic,
              offset: _isExpanded ? Offset.zero : const Offset(0, -0.04),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // If the parent provides a finite max height, use it.
                  // Otherwise fall back to a sensible portion of the screen height.
                  final screenHeight = MediaQuery.of(context).size.height;
                  final safeTop = MediaQuery.of(context).padding.top;
                  final toolbarHeight = kToolbarHeight;

                  double availableHeight;
                  if (constraints.maxHeight.isFinite && constraints.maxHeight > 0) {
                    availableHeight = constraints.maxHeight;
                  } else {
                    // Reserve some space for other UI (app bar, paddings).
                    availableHeight = (screenHeight - safeTop - toolbarHeight - 80).clamp(0.0, screenHeight);
                  }

                  return ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: availableHeight),
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: widget.lowStockItems.length,
                      itemBuilder: (context, index) {
                        final item = widget.lowStockItems[index];
                        return ItemCard(
                          item: item,
                          isInShoppingList: true,
                          onInteraction: () {},
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

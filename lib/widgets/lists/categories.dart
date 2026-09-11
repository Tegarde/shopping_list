import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/models/category.dart';
import 'package:shopping_list/models/item.dart';
import 'package:shopping_list/providers/items_provider.dart';
import 'package:shopping_list/providers/categories_provider.dart';
import 'package:shopping_list/providers/search_provider.dart';
import 'package:shopping_list/widgets/lists/items.dart';
import 'package:shopping_list/widgets/cards/item_card.dart';
import 'package:shopping_list/widgets/forms/edit_item_form.dart';

class CategoriesList extends ConsumerWidget {
  const CategoriesList({super.key});

  void _selectCategory(BuildContext context, int index) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) {
          return ItemsList(index: index);
        },
      ),
    );
  }

  void _navigateToEditItem(BuildContext context, Item item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => EditItemScreen(item: item),
    );
  }

  void _deleteItem(WidgetRef ref, String itemId) {
    ref.read(itemProvider.notifier).deleteItem(itemId);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchQuery = ref.watch(searchQueryProvider);

    if (searchQuery.isNotEmpty) {
      final items = ref.watch(itemProvider);
      final regex = RegExp(searchQuery, caseSensitive: false);
      final filteredItems = items
          .where((item) => regex.hasMatch(item.name))
          .toList();

      return Scaffold(
        appBar: AppBar(
          elevation: 2,
          title: Text(
            'Resultados da Pesquisa',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          ),
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
        body: filteredItems.isEmpty
            ? const Center(child: Text('Nenhum item encontrado.'))
            : ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: filteredItems.length,
                itemBuilder: (context, index) {
                  final item = filteredItems[index];
                  return InkWell(
                    onTap: () => _navigateToEditItem(context, item),
                    child: ItemCard(
                      item: item,
                      isInShoppingList: false,
                      onInteraction: () => _deleteItem(ref, item.id!),
                    ),
                  );
                },
              ),
      );
    } else {
      final categoryList = ref.watch(categoryProvider);

      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ...categoryList.asMap().entries.map((entry) {
            final category = entry.value;
            return InkWell(
              onTap: () {
                _selectCategory(context, entry.key);
              },
              splashColor: Theme.of(context).primaryColor,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Theme.of(context).primaryColor.withOpacity(0.15),
                      Theme.of(context).primaryColor.withOpacity(0.05),
                    ],
                  ),
                  border: Border.all(
                    color: Theme.of(context).primaryColor.withOpacity(0.2),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: Icon(
                    Category.iconForName(category.iconName),
                    color: Theme.of(context).primaryColor,
                    size: 28,
                  ),
                  title: Text(
                    category.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_ios,
                    color: Theme.of(context).primaryColor.withOpacity(0.6),
                    size: 18,
                  ),
                ),
              ),
            );
          }),
        ],
      );
    }
  }
}

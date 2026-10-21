import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/models/item.dart';
import 'package:shopping_list/providers/items_provider.dart';
import 'package:shopping_list/providers/categories_provider.dart';
import 'package:shopping_list/providers/search_provider.dart';
import 'package:shopping_list/widgets/lists/items.dart';
import 'package:shopping_list/widgets/cards/item_card.dart';
import 'package:shopping_list/widgets/forms/edit_item_form.dart';
import 'package:shopping_list/widgets/empty_message.dart';

class CategoriesList extends ConsumerWidget {
  const CategoriesList({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(searchQueryProvider);
    final items = ref.watch(itemProvider);
    final categories = ref.watch(categoryProvider);
    final colors = Theme.of(context).colorScheme;
    final filtered = items
        .where(
          (item) =>
              item.name.toLowerCase().contains(query.trim().toLowerCase()),
        )
        .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: TextFormField(
            key: const ValueKey('inventory-search'),
            initialValue: query,
            onChanged: (value) =>
                ref.read(searchQueryProvider.notifier).setQuery(value),
            decoration: const InputDecoration(
              hintText: 'Pesquisar no inventário',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        Expanded(
          child: query.trim().isNotEmpty
              ? filtered.isEmpty
                    ? const EmptyMessage(
                        message:
                            'Nenhum produto encontrado. Experimenta outro nome.',
                        icon: Icons.search_off,
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          return InkWell(
                            onTap: () => _edit(context, item),
                            borderRadius: BorderRadius.circular(18),
                            child: ItemCard(
                              key: ValueKey(item.id ?? item.name),
                              item: item,
                              isInShoppingList: false,
                              onInteraction: () => ref
                                  .read(itemProvider.notifier)
                                  .deleteItem(item.id!),
                            ),
                          );
                        },
                      )
              : categories.isEmpty
              ? const EmptyMessage(
                  message:
                      'Adiciona uma categoria no botão + para organizar os produtos.',
                  icon: Icons.category_outlined,
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  itemCount: categories.length,
                  separatorBuilder: (_, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final count = items
                        .where((item) => item.category.name == category.name)
                        .length;
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: colors.primaryContainer,
                          child: Icon(category.icon, color: colors.primary),
                        ),
                        title: Text(
                          category.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '$count ${count == 1 ? 'produto' : 'produtos'}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ItemsList(index: index),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _edit(BuildContext context, Item item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => EditItemScreen(item: item),
    );
  }
}

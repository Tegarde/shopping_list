import 'package:flutter/material.dart';
import 'package:shopping_list/models/category.dart';
import 'package:shopping_list/widgets/lists/items.dart';

class CategoriesList extends StatelessWidget {
  const CategoriesList({super.key});

  void _selectCategory(
    BuildContext context,
    Map<String, Object> categoryEntry,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) {
          return ItemsList(
            index: categories.values.toList().indexOf(categoryEntry),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: categories.entries.map((category) {
        return InkWell(
          onTap: () {
            _selectCategory(context, category.value);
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
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: Icon(
                category.value['icon'] as IconData,
                color: Theme.of(context).primaryColor,
                size: 28,
              ),
              title: Text(
                category.value['title']! as String,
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
      }).toList(),
    );
  }
}

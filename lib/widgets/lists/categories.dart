import 'package:flutter/material.dart';
import 'package:shopping_list/models/category.dart';
import 'package:shopping_list/widgets/lists/items.dart';

class CategoriesList extends StatelessWidget {
  const CategoriesList({super.key});

  void _selectCategory(
    BuildContext context,
    Map<String, String> categoryEntry,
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
    return GridView(
      padding: const EdgeInsets.all(20),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1,
        crossAxisSpacing: 5,
        mainAxisSpacing: 5,
      ),
      children: categories.entries.map((category) {
        return InkWell(
          onTap: () {
            _selectCategory(context, category.value);
          },
          splashColor: Theme.of(context).colorScheme.tertiary,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Theme.of(context).colorScheme.tertiary.withOpacity(0.7),
            ),
            child: Center(
              child: Stack(
                children: [
                  Image.asset(
                    category.value['icon']!,
                    fit: BoxFit.scaleDown,
                    height: double.infinity,
                    width: double.infinity,
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.all(
                          Radius.circular(16),
                        ),
                      ),
                      child: Text(
                        category.value['title']!,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge!.copyWith(
                          color: Theme.of(context).colorScheme.tertiaryFixed,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

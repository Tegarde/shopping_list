import 'package:flutter/material.dart';
import 'package:shopping_list/models/category.dart';

class CategoryDropdown extends StatelessWidget {
  const CategoryDropdown({super.key, required this.onCategorySelected});

  final void Function(String category) onCategorySelected;

  @override
  Widget build(BuildContext context) {
    onCategorySelected(categories.values.first['title']! as String);
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: DropdownMenu(
        inputDecorationTheme: InputDecorationTheme(
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.primary,
              width: 1.5,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
            borderSide: BorderSide(color: Colors.blue, width: 2),
          ),
        ),
        width: double.infinity,
        menuStyle: MenuStyle(
          maximumSize: WidgetStatePropertyAll(Size.fromWidth(280)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        initialSelection: categories.values.first['title'],
        onSelected: (value) => onCategorySelected(value! as String),
        dropdownMenuEntries: categories.values.map((cat) {
          return DropdownMenuEntry(value: cat['title'], label: cat['title']! as String);
        }).toList(),
      ),
    );
  }
}

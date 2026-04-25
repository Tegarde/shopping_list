import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/models/layout.dart';
import 'package:shopping_list/providers/layout_provider.dart';
import 'package:shopping_list/providers/selected_layout_provider.dart';

class LayoutDropdown extends ConsumerWidget {
  const LayoutDropdown({super.key, required this.onLayoutSelected});

  final void Function(Layout? layout) onLayoutSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final layouts = ref.watch(layoutProvider);
    final selectedLayout = ref.watch(selectedLayoutProvider);

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: DropdownMenu<Layout?>(
        initialSelection: selectedLayout,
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
        hintText: 'Select a layout',
        onSelected: onLayoutSelected,
        dropdownMenuEntries: [
          DropdownMenuEntry(value: null, label: 'None'),
          ...layouts.map((layout) {
            return DropdownMenuEntry(value: layout, label: layout.name);
          }),
        ],
      ),
    );
  }
}

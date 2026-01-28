import 'package:flutter/material.dart';
import 'package:shopping_list/models/layout.dart';

class LayoutCard extends StatelessWidget {
  const LayoutCard({
    super.key,
    required this.layout,
    required this.openLayout,
    required this.activeLayout,
  });

  final bool activeLayout;

  final void Function(String) openLayout;

  final Layout layout;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      trailing: IconButton(
        onPressed: () => openLayout(layout.name),
        icon: Icon(
          (activeLayout)
              ? Icons.keyboard_arrow_left_outlined
              : Icons.keyboard_arrow_down_outlined,
        ),
      ),
      title: Text(layout.name),
      subtitle: !activeLayout
          ? null
          : Column(
              children: [
                ...layout.aisles.map(
                  (aisle) =>
                      SizedBox(width: double.infinity, child: Text(aisle.name)),
                ),
              ],
            ),
    );
  }
}

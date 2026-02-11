import 'package:flutter/material.dart';
import 'package:shopping_list/models/layout.dart';
import 'package:shopping_list/widgets/aisles_grid.dart';
import 'package:shopping_list/widgets/forms/edit_layout_form.dart';

class LayoutCard extends StatelessWidget {
  const LayoutCard({
    super.key,
    required this.layout,
    required this.openLayout,
    required this.activeLayout,
    required this.deleteLayout,
  });

  final bool activeLayout;

  final void Function(String) openLayout;

  final void Function(String) deleteLayout;

  final Layout layout;

  void _editLayout(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EditLayoutScreen(layout: layout),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => openLayout(layout.name),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      layout.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => openLayout(layout.name),
                    icon: Icon(
                      (activeLayout)
                          ? Icons.keyboard_arrow_left_outlined
                          : Icons.keyboard_arrow_down_outlined,
                      color: theme.iconTheme.color,
                    ),
                  ),
                ],
              ),
              if (activeLayout) ...[
                const SizedBox(height: 8),
                AislesGrid(aisles: layout.aisles),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Spacer(),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor:
                            Theme.of(context).colorScheme.primary,
                        side: BorderSide(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      onPressed: () => _editLayout(context),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Editar'),
                    ),
                    const SizedBox(width: 8),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor:
                            Theme.of(context).colorScheme.primary,
                        side: BorderSide(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      onPressed: () => deleteLayout(layout.id ?? ''),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Apagar'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

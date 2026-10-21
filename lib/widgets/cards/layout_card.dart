import 'package:flutter/material.dart';
import 'package:shopping_list/models/layout.dart';
import 'package:shopping_list/widgets/aisles_grid.dart';
import 'package:shopping_list/widgets/forms/edit_layout_form.dart';
import 'package:shopping_list/widgets/animated_reveal.dart';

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
      MaterialPageRoute(builder: (context) => EditLayoutScreen(layout: layout)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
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
                    tooltip: activeLayout
                        ? 'Fechar corredores'
                        : 'Ver corredores',
                    icon: AnimatedRotation(
                      turns: activeLayout ? .5 : 0,
                      duration: AnimatedReveal.durationOf(context),
                      curve: Curves.easeInOutCubic,
                      child: Icon(
                        Icons.expand_more,
                        color: theme.iconTheme.color,
                      ),
                    ),
                  ),
                ],
              ),
              AnimatedReveal(
                expanded: activeLayout,
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    AislesGrid(aisles: layout.aisles),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: Theme.of(
                              context,
                            ).colorScheme.primary,
                            side: BorderSide(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                          ),
                          onPressed: () => _editLayout(context),
                          icon: const Icon(Icons.edit_outlined, size: 24),
                          label: const Text(
                            'Editar',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: Theme.of(
                              context,
                            ).colorScheme.primary,
                            side: BorderSide(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                          ),
                          onPressed: () => deleteLayout(layout.id ?? ''),
                          icon: const Icon(Icons.delete_outline, size: 24),
                          label: const Text(
                            'Apagar',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

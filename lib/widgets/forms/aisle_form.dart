import 'package:flutter/material.dart';
import 'package:shopping_list/controllers/aisle_form_data.dart';
import 'package:shopping_list/widgets/category_dropdown.dart';

class AisleForm extends StatefulWidget {
  const AisleForm({super.key, required this.formData, required this.onRemove});
  final AisleFormData formData;
  final VoidCallback onRemove;

  @override
  State<AisleForm> createState() {
    return _AisleFormState();
  }
}

class _AisleFormState extends State<AisleForm> {
  @override
  Widget build(BuildContext context) {
    final data = widget.formData;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.store,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    data.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.delete,
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                  onPressed: widget.onRemove,
                  tooltip: "Remover corredor",
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              "Categorias",
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...List.generate(data.categoryControllers.length, (i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: CategoryDropdown(
                        onCategorySelected: (value) =>
                            data.categoryControllers[i].text = value,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.close,
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                      onPressed: () {
                        setState(() {
                          data.removeCategory(i);
                        });
                      },
                      tooltip: "Remover categoria",
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  data.addCategory();
                });
              },
              icon: const Icon(Icons.add),
              label: const Text("Adicionar categoria"),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

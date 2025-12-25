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
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    data.name,
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.delete),
                  color: Theme.of(context).colorScheme.primary,
                  onPressed: widget.onRemove,
                ),
              ],
            ),

            const SizedBox(height: 10),

            Text("Categorias", style: TextStyle(fontWeight: FontWeight.bold)),

            ...List.generate(data.categoryControllers.length, (i) {
              return Row(
                children: [
                  Expanded(
                    child: CategoryDropdown(
                      onCategorySelected: (value) =>
                          data.categoryControllers[i].text = value,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete),
                    onPressed: () {
                      setState(() {
                        data.removeCategory(i);
                      });
                    },
                  ),
                ],
              );
            }),

            TextButton.icon(
              onPressed: () {
                setState(() {
                  data.addCategory();
                });
              },
              icon: Icon(Icons.add),
              label: Text("Adiciona uma categoria"),
            ),
          ],
        ),
      ),
    );
  }
}

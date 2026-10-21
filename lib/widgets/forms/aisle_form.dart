import 'package:flutter/material.dart';
import 'package:shopping_list/controllers/aisle_form_data.dart';

class AisleForm extends StatefulWidget {
  const AisleForm({super.key, required this.formData, required this.onRemove});
  final AisleFormData formData;
  final VoidCallback onRemove;
  @override
  State<AisleForm> createState() => _AisleFormState();
}

class _AisleFormState extends State<AisleForm> {
  @override
  Widget build(BuildContext context) {
    final data = widget.formData;
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.view_week_outlined),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    data.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Remover corredor',
                  onPressed: widget.onRemove,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < data.categoryControllers.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: data.categoryControllers[i],
                        decoration: InputDecoration(
                          labelText: 'Categoria ${i + 1}',
                          hintText: 'Ex.: Frutas',
                          prefixIcon: const Icon(Icons.label_outline),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remover categoria',
                      onPressed: () => setState(() => data.removeCategory(i)),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
            TextButton.icon(
              onPressed: () => setState(data.addCategory),
              icon: const Icon(Icons.add),
              label: const Text('Adicionar categoria'),
            ),
          ],
        ),
      ),
    );
  }
}

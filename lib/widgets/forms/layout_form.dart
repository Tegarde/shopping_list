import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/controllers/aisle_form_data.dart';
import 'package:shopping_list/models/layout.dart';
import 'package:shopping_list/providers/layout_provider.dart';
import 'package:shopping_list/widgets/forms/aisle_form.dart';

class LayoutForm extends ConsumerStatefulWidget {
  const LayoutForm({super.key});

  @override
  ConsumerState<LayoutForm> createState() => _LayoutFormState();
}

class _LayoutFormState extends ConsumerState<LayoutForm> {
  var _isLoading = false;

  final layoutNameController = TextEditingController();

  List<AisleFormData> aisles = [AisleFormData(0)];

  void addAisle(int index) {
    setState(() {
      aisles.add(AisleFormData(index));
    });
  }

  void removeAisle(int index) {
    setState(() {
      aisles.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: layoutNameController,
            decoration: InputDecoration(
              labelText: "Nome do Hipermercado",
              hintText: "Ex: Continente",
              prefixIcon: Icon(Icons.store),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            "Corredores",
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...aisles.map((e) {
            final index = aisles.indexOf(e);
            return AisleForm(
              formData: e,
              onRemove: () => removeAisle(index),
            );
          }),
          const SizedBox(height: 12),
          if (!_isLoading)
            ElevatedButton.icon(
              onPressed: () => addAisle(aisles.length),
              icon: const Icon(Icons.add),
              label: const Text("Adicionar corredor"),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: CircularProgressIndicator(),
            ),
          const SizedBox(height: 24),
          if (!_isLoading)
            ElevatedButton.icon(
              icon: const Icon(Icons.save),
              onPressed: saveLayout,
              label: const Text("Gravar hipermercado"),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
        ],
      ),
    );
  }

  void saveLayout() async {
    final layout = Layout(
      name: layoutNameController.text,
      aisles: aisles.map((a) => a.toAisle()).toList(),
    );
    setState(() {
      _isLoading = true;
    });
    await ref.read(layoutProvider.notifier).addLayout(layout);
    setState(() {
      _isLoading = false;
    });
    Navigator.of(context).pop();
  }
}

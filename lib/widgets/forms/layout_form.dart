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
      padding: EdgeInsets.all(10),
      child: Column(
        children: [
          TextField(
            controller: layoutNameController,
            decoration: InputDecoration(
              labelStyle: Theme.of(context).textTheme.bodyLarge!.copyWith(
                color: Theme.of(context).colorScheme.onTertiaryContainer,
              ),
              labelText: "Nome do Hipermercado",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...aisles.map((e) {
            return AisleForm(
              formData: e,
              onRemove: () => removeAisle(aisles.indexOf(aisles.last)),
            );
          }),
          if (_isLoading) const CircularProgressIndicator(),
          if (!_isLoading)
            ElevatedButton.icon(
              onPressed: () => addAisle(aisles.length),
              icon: Icon(Icons.add_box_outlined),
              label: Text("Adiciona um corredor"),
            ),
          const SizedBox(height: 20),
          if (!_isLoading)
            ElevatedButton.icon(
              icon: Icon(Icons.save),
              onPressed: saveLayout,
              label: Text("Grava"),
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

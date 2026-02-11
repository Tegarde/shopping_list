import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/controllers/aisle_form_data.dart';
import 'package:shopping_list/models/layout.dart';
import 'package:shopping_list/providers/layout_provider.dart';
import 'package:shopping_list/widgets/forms/aisle_form.dart';

class EditLayoutScreen extends ConsumerStatefulWidget {
  const EditLayoutScreen({super.key, required this.layout});

  final Layout layout;

  @override
  ConsumerState<EditLayoutScreen> createState() => _EditLayoutScreenState();
}

class _EditLayoutScreenState extends ConsumerState<EditLayoutScreen> {
  var _isLoading = false;
  var _isNameFilled = false;

  late TextEditingController layoutNameController;
  late List<AisleFormData> aisles;

  @override
  void initState() {
    super.initState();
    layoutNameController = TextEditingController(text: widget.layout.name);
    aisles = widget.layout.aisles
        .asMap()
        .entries
        .map((entry) => AisleFormData.fromAisle(entry.key, entry.value))
        .toList();

    layoutNameController.addListener(() {
      setState(() {
        _isNameFilled = layoutNameController.text.isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    layoutNameController.dispose();
    super.dispose();
  }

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
    return Scaffold(
      appBar: AppBar(
        title: const Text("Editar Hipermercado"),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Layout Name Input
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: layoutNameController,
                decoration: InputDecoration(
                  labelText: "Nome do Hipermercado",
                  hintText: "Ex: Continente",
                  prefixIcon: Icon(Icons.store, color: Theme.of(context).colorScheme.primary),
                  floatingLabelBehavior: FloatingLabelBehavior.never,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: Theme.of(context).colorScheme.primary,
                      width: 2,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 18,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            
            // Aisles Section Header
            Row(
              children: [
                Icon(Icons.layers, color: Theme.of(context).colorScheme.primary, size: 24),
                const SizedBox(width: 12),
                Text(
                  "Corredores",
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Aisles List
            ...aisles.map((e) {
              final index = aisles.indexOf(e);
              return AisleForm(
                formData: e,
                onRemove: () => removeAisle(index),
              );
            }),
            
            const SizedBox(height: 16),
            
            // Add Aisle Button
            if (!_isLoading)
              ElevatedButton.icon(
                onPressed: () => addAisle(aisles.length),
                icon: const Icon(Icons.add),
                label: const Text("Adicionar corredor"),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: Theme.of(context).colorScheme.secondary,
                  foregroundColor: Theme.of(context).colorScheme.onSecondary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            
            // Loading Indicator
            if (_isLoading)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: SizedBox(
                    width: 50,
                    height: 50,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ),
            
            const SizedBox(height: 24),
            
            // Save Button
            if (!_isLoading)
              ElevatedButton.icon(
                icon: const Icon(Icons.save),
                onPressed: _isNameFilled ? saveLayout : null,
                label: const Text("Atualizar hipermercado"),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: _isNameFilled 
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.primary.withOpacity(0.5),
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: _isNameFilled ? 4 : 0,
                ),
              ),
            
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void saveLayout() async {
    final layout = Layout(
      id: widget.layout.id,
      name: layoutNameController.text,
      aisles: aisles.map((a) => a.toAisle()).toList(),
    );
    setState(() {
      _isLoading = true;
    });
    await ref.read(layoutProvider.notifier).updateLayout(layout);
    setState(() {
      _isLoading = false;
    });
    Navigator.of(context).pop();
  }
}

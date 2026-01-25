import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/models/category.dart';
import 'package:shopping_list/models/item.dart';
import 'package:shopping_list/providers/items_provider.dart';

class CreateItemScreen extends ConsumerStatefulWidget {
  const CreateItemScreen({super.key, required this.category});

  final Category category;

  @override
  ConsumerState<CreateItemScreen> createState() => _CreateItemScreenState();
}

class _CreateItemScreenState extends ConsumerState<CreateItemScreen> {
  late TextEditingController _nameController;
  late TextEditingController _availableQuantityController;
  late TextEditingController _neededQuantityController;
  late TextEditingController _thresholdQuantityController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _availableQuantityController = TextEditingController();
    _neededQuantityController = TextEditingController();
    _thresholdQuantityController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _availableQuantityController.dispose();
    _neededQuantityController.dispose();
    _thresholdQuantityController.dispose();
    super.dispose();
  }

  void _saveItem() {
    final name = _nameController.text.trim();
    final availableQuantity =
        double.tryParse(_availableQuantityController.text) ?? 0.0;
    final neededQuantity =
        double.tryParse(_neededQuantityController.text) ?? 0.0;
    final thresholdQuantity =
        double.tryParse(_thresholdQuantityController.text) ?? 0.0;

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, insira o nome do item')),
      );
      return;
    }

    final item = Item(
      name: name,
      category: widget.category,
      availableQuantity: availableQuantity,
      neededQuantity: neededQuantity,
      thresholdQuantity: thresholdQuantity,
    );

    ref.read(itemProvider.notifier).addItem(item).then((_) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Item adicionado com sucesso!')),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Adicionar ${categories[widget.category]!['title']}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nome do Item',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _availableQuantityController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Quantidade Disponível',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _thresholdQuantityController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Quantidade Mínima para Reposição',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _neededQuantityController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Quantidade Necessária',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveItem,
                child: const Text('Adicionar Item'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

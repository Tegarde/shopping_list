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

  void _saveItem() async {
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

    // Check if item already exists
    final exists = await ref.read(itemProvider.notifier).itemExists(name);
    if (exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Este item já existe!')),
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

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool isNumeric = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isNumeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Theme.of(context).primaryColor.withOpacity(0.05),
            Theme.of(context).scaffoldBackgroundColor,
          ],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with close button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.add_shopping_cart,
                            color: Theme.of(context).primaryColor,
                            size: 28,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Adicionar ${categories[widget.category]!['title']}',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Preencha os dados do novo item',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Item Name Section
              Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Theme.of(context).primaryColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Informações Básicas',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildInputField(
                controller: _nameController,
                label: 'Nome do Item',
                hint: 'Ex: Banana',
                icon: Icons.label,
              ),
              const SizedBox(height: 24),

              // Quantities Section
              Row(
                children: [
                  Icon(
                    Icons.scale,
                    color: Theme.of(context).primaryColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Quantidades',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildInputField(
                controller: _availableQuantityController,
                label: 'Quantidade Disponível',
                hint: '0.0',
                icon: Icons.inventory_2,
                isNumeric: true,
              ),
              const SizedBox(height: 12),
              _buildInputField(
                controller: _thresholdQuantityController,
                label: 'Quantidade Mínima',
                hint: '0.0',
                icon: Icons.warning,
                isNumeric: true,
              ),
              const SizedBox(height: 12),
              _buildInputField(
                controller: _neededQuantityController,
                label: 'Quantidade Necessária',
                hint: '0.0',
                icon: Icons.add_circle,
                isNumeric: true,
              ),
              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _saveItem,
                  icon: const Icon(Icons.check_circle),
                  label: const Text(
                    'Adicionar Item',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
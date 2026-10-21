import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/models/category.dart';
import 'package:shopping_list/models/item.dart';
import 'package:shopping_list/providers/items_provider.dart';
import 'package:shopping_list/utils/quantity.dart';
import 'package:shopping_list/widgets/quantity_input_field.dart';
import 'package:shopping_list/models/item_change.dart';
import 'package:shopping_list/widgets/item_feedback.dart';

class ProductForm extends ConsumerStatefulWidget {
  const ProductForm({super.key, required this.category, this.item});
  final Category category;
  final Item? item;
  @override
  ConsumerState<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends ConsumerState<ProductForm> {
  late final _name = TextEditingController(text: widget.item?.name ?? '');
  late final _available = TextEditingController(
    text: formatQuantity(widget.item?.availableQuantity ?? 0),
  );
  late final _minimum = TextEditingController(
    text: formatQuantity(widget.item?.thresholdQuantity ?? 0),
  );
  late final _needed = TextEditingController(
    text: formatQuantity(widget.item?.neededQuantity ?? 1),
  );
  bool _saving = false;
  String? _error;
  @override
  void dispose() {
    for (final controller in [_name, _available, _minimum, _needed]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final name = _name.text.trim();
    final available = parseQuantity(_available.text);
    final minimum = parseQuantity(_minimum.text);
    final needed = parseQuantity(_needed.text);
    if (name.isEmpty ||
        available == null ||
        minimum == null ||
        needed == null) {
      setState(
        () => _error =
            'Preenche o nome e usa quantidades válidas, iguais ou superiores a zero.',
      );
      return;
    }
    if (needed < minimum) {
      setState(
        () => _error = 'O objetivo em casa não pode ser inferior ao mínimo.',
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final notifier = ref.read(itemProvider.notifier);
      if (widget.item == null && await notifier.itemExists(name)) {
        if (mounted) {
          setState(() => _error = 'Já existe um produto com este nome.');
        }
        return;
      }
      final item = Item(
        id: widget.item?.id,
        name: name,
        category: widget.category,
        availableQuantity: available,
        neededQuantity: needed,
        thresholdQuantity: minimum,
      );
      UndoableItemAction? action;
      if (widget.item == null) {
        await notifier.addItem(item);
      } else {
        action = await notifier.updateItemWithUndo(item);
      }
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      if (action != null) {
        showItemFeedback(messenger, 'Produto guardado no inventário.', action);
      } else {
        messenger.clearSnackBars();
        messenger.showSnackBar(
          const SnackBar(content: Text('Produto guardado no inventário.')),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'Não foi possível guardar. Verifica a ligação e tenta novamente.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FractionallySizedBox(
      heightFactor: .9,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(widget.item == null ? 'Novo produto' : 'Editar produto'),
          actions: [
            IconButton(
              tooltip: 'Fechar',
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.category.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _name,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Nome do produto',
                    hintText: 'Ex.: Maçãs',
                    prefixIcon: Icon(Icons.label_outline),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Quantidades',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'O produto entra na lista quando o disponível atinge o mínimo.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                QuantityInputField(
                  controller: _available,
                  label: 'Disponível em casa',
                  hint: '0',
                  icon: Icons.inventory_2_outlined,
                ),
                const SizedBox(height: 20),
                QuantityInputField(
                  controller: _minimum,
                  label: 'Mínimo em casa',
                  hint: '0',
                  icon: Icons.low_priority,
                ),
                const SizedBox(height: 20),
                QuantityInputField(
                  controller: _needed,
                  label: 'Objetivo em casa',
                  hint: '1',
                  icon: Icons.shopping_basket_outlined,
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: Text(
                      _error!,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
                const SizedBox(height: 28),
                FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check),
                  label: Text(_saving ? 'A guardar…' : 'Guardar produto'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

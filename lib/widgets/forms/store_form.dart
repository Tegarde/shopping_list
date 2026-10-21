import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/controllers/aisle_form_data.dart';
import 'package:shopping_list/models/layout.dart';
import 'package:shopping_list/providers/layout_provider.dart';
import 'package:shopping_list/widgets/forms/aisle_form.dart';

class StoreForm extends ConsumerStatefulWidget {
  const StoreForm({super.key, this.layout});
  final Layout? layout;
  @override
  ConsumerState<StoreForm> createState() => _StoreFormState();
}

class _StoreFormState extends ConsumerState<StoreForm> {
  late final _name = TextEditingController(text: widget.layout?.name ?? '');
  late final List<AisleFormData> _aisles = widget.layout == null
      ? [AisleFormData(0)]
      : widget.layout!.aisles
            .asMap()
            .entries
            .map((entry) => AisleFormData.fromAisle(entry.key, entry.value))
            .toList();
  bool _saving = false;
  String? _error;
  @override
  void dispose() {
    _name.dispose();
    for (final aisle in _aisles) {
      aisle.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_name.text.trim().isEmpty) {
      setState(() => _error = 'Introduz o nome do hipermercado.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final layout = Layout(
        id: widget.layout?.id,
        name: _name.text.trim(),
        aisles: _aisles.map((aisle) => aisle.toAisle()).toList(),
      );
      final provider = ref.read(layoutProvider.notifier);
      if (widget.layout == null) {
        await provider.addLayout(layout);
      } else {
        await provider.updateLayout(layout);
      }
      if (mounted) Navigator.of(context).pop();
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
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.layout == null ? 'Novo hipermercado' : 'Editar hipermercado',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _name,
                    decoration: const InputDecoration(
                      labelText: 'Nome do hipermercado',
                      hintText: 'Ex.: Continente',
                      prefixIcon: Icon(Icons.storefront_outlined),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'O caminho pelas compras',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Adiciona as categorias pela ordem dos corredores da loja.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  for (final aisle in _aisles)
                    AisleForm(
                      key: ObjectKey(aisle),
                      formData: aisle,
                      onRemove: () {
                        setState(() => _aisles.remove(aisle));
                        // Delay disposal until the text fields have left the tree.
                        WidgetsBinding.instance.addPostFrameCallback(
                          (_) => aisle.dispose(),
                        );
                      },
                    ),
                  OutlinedButton.icon(
                    onPressed: _saving
                        ? null
                        : () => setState(
                            () => _aisles.add(AisleFormData(_aisles.length)),
                          ),
                    icon: const Icon(Icons.add),
                    label: const Text('Adicionar corredor'),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(
                        _error!,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: const Icon(Icons.check),
                    label: Text(
                      _saving ? 'A guardar…' : 'Guardar hipermercado',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

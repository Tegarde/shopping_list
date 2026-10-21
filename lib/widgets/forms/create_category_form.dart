import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopping_list/models/mdi_icon_catalog.dart';
import 'package:shopping_list/providers/categories_provider.dart';

class CreateCategoryScreen extends ConsumerStatefulWidget {
  const CreateCategoryScreen({super.key});

  @override
  ConsumerState<CreateCategoryScreen> createState() =>
      _CreateCategoryScreenState();
}

class _CreateCategoryScreenState extends ConsumerState<CreateCategoryScreen> {
  final _titleController = TextEditingController();
  late MdiIconEntry _selectedIcon;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedIcon =
        MdiIconCatalog.find('mdi-shape') ?? MdiIconCatalog.all.first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, insira o nome da categoria')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await ref
          .read(categoryProvider.notifier)
          .addCategory(
            title: title,
            icon: _selectedIcon.icon,
            iconName: _selectedIcon.name,
          );
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Categoria adicionada com sucesso!')),
      );
    } on CategoryAlreadyExistsException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Esta categoria já existe!')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            20 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Nova categoria',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    tooltip: 'Fechar',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _titleController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Nome',
                  prefixIcon: Icon(Icons.label_outline),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              Text('Ícone', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(child: Icon(_selectedIcon.icon)),
                title: Text(_selectedIcon.name.replaceFirst('mdi-', '')),
                trailing: const Icon(Icons.chevron_right),
                onTap: _chooseIcon,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: const Text('Guardar categoria'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _chooseIcon() async {
    final selectedIcon = await showModalBottomSheet<MdiIconEntry>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const _MdiIconPickerSheet(),
    );
    if (selectedIcon != null && mounted) {
      setState(() => _selectedIcon = selectedIcon);
    }
  }
}

class _MdiIconPickerSheet extends StatefulWidget {
  const _MdiIconPickerSheet();

  @override
  State<_MdiIconPickerSheet> createState() => _MdiIconPickerSheetState();
}

class _MdiIconPickerSheetState extends State<_MdiIconPickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final icons = MdiIconCatalog.search(_query);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.75,
          child: Column(
            children: [
              Text(
                'Escolher ícone',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Pesquisar ícones',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.clear),
                          tooltip: 'Limpar pesquisa',
                        ),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: icons.isEmpty
                    ? const Center(child: Text('Nenhum ícone encontrado'))
                    : GridView.builder(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 6,
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                            ),
                        itemCount: icons.length,
                        itemBuilder: (context, index) {
                          final icon = icons[index];
                          return IconButton.filledTonal(
                            onPressed: () => Navigator.of(context).pop(icon),
                            icon: Icon(icon.icon),
                            tooltip: icon.name.replaceFirst('mdi-', ''),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

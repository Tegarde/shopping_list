import 'package:flutter/material.dart';
import 'package:shopping_list/widgets/forms/layout_form.dart';

class NewLayoutScreen extends StatelessWidget {
  const NewLayoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.tertiaryFixedDim,
            Theme.of(context).colorScheme.tertiaryContainer.withOpacity(0.8),
          ],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          elevation: 2,
          title: Row(
            children: [
              Icon(
                Icons.layers,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
              const SizedBox(width: 12),
              Text(
                'Novo Hipermercado',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ],
          ),
          backgroundColor: Theme.of(context).colorScheme.onTertiaryFixedVariant,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: LayoutForm(),
      ),
    );
  }
}

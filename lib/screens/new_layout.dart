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
            Theme.of(context).colorScheme.tertiaryContainer.withOpacity(0.9),
          ],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          elevation: 1,
          title: Row(
            children: [
              Icon(
                Icons.layers,
                color: Theme.of(context).colorScheme.onPrimary,
                size: 26,
              ),
              const SizedBox(width: 14),
              Text(
                'Novo Hipermercado',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onPrimary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          backgroundColor: Theme.of(context).colorScheme.onTertiaryFixedVariant,
          centerTitle: false,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
            onPressed: () => Navigator.of(context).pop(),
            tooltip: "Voltar",
          ),
        ),
        body: LayoutForm(),
      ),
    );
  }
}

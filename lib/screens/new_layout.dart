import 'package:flutter/material.dart';
import 'package:shopping_list/widgets/forms/layout_form.dart';

class NewLayoutScreen extends StatelessWidget {
  const NewLayoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.tertiaryFixedDim,
      appBar: AppBar(
        title: Text('Adiciona um novo layout', style: Theme.of(context).textTheme.titleLarge),
        backgroundColor: Theme.of(context).colorScheme.tertiaryFixedDim,
      ),
      body: LayoutForm(),
    );
  }
}

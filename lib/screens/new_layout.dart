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
      child: LayoutForm(),
    );
  }
}

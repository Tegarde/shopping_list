import 'package:flutter/material.dart';

class CustomizableIconButton extends StatelessWidget {
  const CustomizableIconButton({
    required this.text,
    required this.onPressed,
    required this.icon,
    super.key,
  });

  final String text;
  final void Function() onPressed;
  final Icon icon;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      label: Text(text, style: Theme.of(context).textTheme.bodyLarge),
      icon: icon,
      style: TextButton.styleFrom(iconSize: 25),
    );
  }
}

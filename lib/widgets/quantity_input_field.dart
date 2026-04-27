import 'package:flutter/material.dart';

class QuantityInputField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final double increment;
  final VoidCallback? onChanged;

  const QuantityInputField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.increment = 1.0,
    this.onChanged,
  });

  @override
  State<QuantityInputField> createState() => _QuantityInputFieldState();
}

class _QuantityInputFieldState extends State<QuantityInputField> {
  void _incrementQuantity() {
    final currentValue = double.tryParse(widget.controller.text) ?? 0.0;
    final newValue = currentValue + widget.increment;
    widget.controller.text = newValue.toString();
    widget.onChanged?.call();
  }

  void _decrementQuantity() {
    final currentValue = double.tryParse(widget.controller.text) ?? 0.0;
    final newValue = (currentValue - widget.increment).clamp(0.0, double.infinity);
    widget.controller.text = newValue.toString();
    widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        prefixIcon: Icon(widget.icon),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.remove),
              onPressed: _decrementQuantity,
              tooltip: 'Diminuir',
              padding: const EdgeInsets.symmetric(horizontal: 4),
              constraints: const BoxConstraints(),
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: _incrementQuantity,
              tooltip: 'Aumentar',
              padding: const EdgeInsets.symmetric(horizontal: 4),
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: Theme.of(context).primaryColor, width: 2),
        ),
      ),
    );
  }
}

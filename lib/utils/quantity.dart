double? parseQuantity(String text) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  return value != null && value.isFinite && value >= 0 ? value : null;
}

String formatQuantity(double value) =>
    (value == value.truncateToDouble()
            ? value.toStringAsFixed(0)
            : value.toString())
        .replaceAll('.', ',');

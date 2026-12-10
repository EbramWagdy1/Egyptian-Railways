String formatCurrencyAmount(num amount) {
  final formatted = amount.toStringAsFixed(2);
  return formatted.endsWith('.00')
      ? formatted.substring(0, formatted.length - 3)
      : formatted;
}

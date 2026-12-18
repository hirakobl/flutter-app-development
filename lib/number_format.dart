String formatNumber(double value) {
  if (value == 0) {
    return '0';
  }

  final parts = value.toStringAsPrecision(12).split('e');
  final significand = parts.first;
  final trimmed = significand.contains('.')
      ? significand
            .replaceFirst(RegExp(r'0+$'), '')
            .replaceFirst(RegExp(r'\.$'), '')
      : significand;

  return [trimmed.replaceFirst('.', ','), ...parts.skip(1)].join('e');
}

// Form input only. Keep storage and accounting calculations unchanged.
String _latinDigits(String value) =>
    value.trim().replaceAllMapped(RegExp(r'[٠-٩۰-۹]'), (match) {
      final digit = match[0]!.codeUnitAt(0);
      return (digit >= 0x06f0 ? digit - 0x06f0 : digit - 0x0660).toString();
    });

/// Arabic thousands separators are explicit. A lone ASCII comma remains a
/// decimal separator, matching existing behavior in this Arabic app.
double? parseInstallment(String input) {
  var value = _latinDigits(input).replaceAll('٫', '.').replaceAll('،', ',');
  if (RegExp(r'^\d{1,3}(?:٬\d{3})+(?:\.\d+)?$').hasMatch(value)) {
    value = value.replaceAll('٬', '');
  } else if (RegExp(r'^\d{1,3}(?:,\d{3})+\.\d+$').hasMatch(value)) {
    value = value.replaceAll(',', '');
  } else if (RegExp(r'^(?:\d+)?[,]\d+$').hasMatch(value)) {
    value = value.replaceFirst(',', '.');
  }
  if (!RegExp(r'^(?:\d+(?:\.\d*)?|\.\d+)$').hasMatch(value)) {
    return null;
  }
  final amount = double.tryParse(value);
  return amount != null && amount.isFinite && amount > 0 ? amount : null;
}

int? parseStartYear(String input) {
  final value = _latinDigits(input);
  if (!RegExp(r'^[1-9][0-9]{3}$').hasMatch(value)) return null;
  return int.parse(value);
}

int? parseDueDay(String input) {
  final value = _latinDigits(input);
  if (!RegExp(r'^\d{1,2}$').hasMatch(value)) return null;
  final day = int.parse(value);
  return day >= 1 && day <= 28 ? day : null;
}

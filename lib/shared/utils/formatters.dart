/// Utilidades de formato para moneda COP y números (TRECE OS).
String formatCurrency(num value) {
  final intVal = value.round();
  final isNegative = intVal < 0;
  final digits = intVal.abs().toString();
  final buffer = StringBuffer();

  for (var i = 0; i < digits.length; i++) {
    final reverseIdx = digits.length - i;
    buffer.write(digits[i]);
    if (reverseIdx > 1 && reverseIdx % 3 == 1) {
      buffer.write('.');
    }
  }

  return '${isNegative ? '-' : ''}\$ ${buffer.toString()}';
}

String formatNumber(num value) {
  final intVal = value.round();
  final digits = intVal.abs().toString();
  final buffer = StringBuffer();

  for (var i = 0; i < digits.length; i++) {
    final reverseIdx = digits.length - i;
    buffer.write(digits[i]);
    if (reverseIdx > 1 && reverseIdx % 3 == 1) {
      buffer.write('.');
    }
  }

  return '${intVal < 0 ? '-' : ''}${buffer.toString()}';
}

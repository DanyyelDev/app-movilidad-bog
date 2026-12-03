/// Utilidades de formato en español de Colombia, sin dependencias externas.
library;

String formatCop(num value) {
  final v = value.round();
  final negative = v < 0;
  final digits = v.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write('.');
    buf.write(digits[i]);
  }
  return '${negative ? '-' : ''}\$ $buf';
}

/// Versión corta para cifras grandes: "$ 90 M", "$ 1,2 M", "$ 850 mil".
String formatCopShort(num value) {
  final v = value.abs();
  final sign = value < 0 ? '-' : '';
  if (v >= 1000000) {
    final m = v / 1000000;
    final txt = m >= 10 ? m.round().toString() : _decimal(m, 1);
    return '$sign\$ $txt M';
  }
  if (v >= 1000) return '$sign\$ ${(v / 1000).round()} mil';
  return formatCop(value);
}

String formatMinutes(num minutes) {
  final m = minutes.round();
  if (m < 60) return '$m min';
  final h = m ~/ 60;
  final r = m % 60;
  return r == 0 ? '$h h' : '$h h $r min';
}

String formatKm(num km) {
  if (km < 1) return '${(km * 1000).round()} m';
  return '${_decimal(km, 1)} km';
}

String formatCo2(num grams) {
  if (grams < 1) return '0 g CO₂e';
  if (grams < 1000) return '${grams.round()} g CO₂e';
  return '${_decimal(grams / 1000, 1)} kg CO₂e';
}

String _decimal(num v, int places) =>
    v.toStringAsFixed(places).replaceAll('.', ',');

String formatDecimal(num v, [int places = 1]) => _decimal(v, places);

const _months = [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun',
  'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
];

String formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

/// Minúsculas y sin tildes, para comparar texto libre.
String normalize(String input) {
  const from = 'áàäâéèëêíìïîóòöôúùüûñ';
  const to = 'aaaaeeeeiiiioooouuuun';
  final lower = input.toLowerCase();
  final buf = StringBuffer();
  for (final ch in lower.split('')) {
    final i = from.indexOf(ch);
    buf.write(i >= 0 ? to[i] : ch);
  }
  return buf.toString();
}

/// Convierte "90.000.000" o "90000000" en número.
double? parseNumber(String text) {
  final cleaned = text.replaceAll('.', '').replaceAll(' ', '').replaceAll(',', '.');
  if (cleaned.isEmpty) return null;
  return double.tryParse(cleaned);
}

String _two(int v) => v.toString().padLeft(2, '0');

/// Fecha dd/mm/aaaa (guía 5.5: «Actualizado: dd/mm/aaaa»).
String formatDateNumeric(DateTime d) => '${_two(d.day)}/${_two(d.month)}/${d.year}';

String formatTime(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

String formatKg(num grams) => '${_decimal(grams / 1000, 1)} kg';

const _weekdays = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

/// Inicial del día de la semana (0 = lunes).
String weekdayInitial(int i) => _weekdays[i];

const _weekdayNames = ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'];

String weekdayName(int i) => _weekdayNames[i];

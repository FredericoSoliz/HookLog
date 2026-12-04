import 'units.dart';

const List<String> _compassPoints = [
  'N',
  'NE',
  'E',
  'SE',
  'S',
  'SW',
  'W',
  'NW',
];

/// Converts a direction in degrees into one of the 8 compass points.
String compassDirection(int degrees) {
  final normalized = degrees % 360;
  final index = ((normalized + 22.5) ~/ 45) % 8;
  return _compassPoints[index];
}

/// Describes how long ago [time] was, relative to [now].
String timeAgo(DateTime time, DateTime now) {
  final elapsed = now.difference(time);
  if (elapsed.inMinutes < 1) return 'just now';
  if (elapsed.inHours < 1) return '${elapsed.inMinutes} min ago';
  if (elapsed.inDays < 1) return '${elapsed.inHours} h ago';
  return '${elapsed.inDays} d ago';
}

/// Writes [value] with up to [decimals] decimals, dropping trailing zeros.
String formatDecimal(double value, int decimals) {
  final text = value.toStringAsFixed(decimals);
  if (!text.contains('.')) return text;
  return text.replaceFirst(RegExp(r'\.?0+$'), '');
}

/// Writes a weight stored in kilograms in the given unit, e.g. "2.4 kg".
String formatWeight(double kg, WeightUnit unit) =>
    '${formatDecimal(unit.fromKg(kg), 2)} ${unit.symbol}';

/// Writes a length stored in centimetres in the given unit, e.g. "62 cm".
String formatLength(double cm, LengthUnit unit) =>
    '${formatDecimal(unit.fromCm(cm), 1)} ${unit.symbol}';

/// Writes a count with the singular or plural word, e.g. "1 catch".
String countLabel(int count, String singular, String plural) =>
    '$count ${count == 1 ? singular : plural}';

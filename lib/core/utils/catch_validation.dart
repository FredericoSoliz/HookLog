/// Longest species name accepted in the catch form.
const int maxSpeciesLength = 50;

/// Reads a decimal number typed by the user, accepting a comma or a dot.
double? parseDecimal(String? text) {
  final value = text?.trim().replaceAll(',', '.') ?? '';
  if (value.isEmpty) return null;
  return double.tryParse(value);
}

/// Checks that the species is filled in and not too long.
String? validateSpecies(String? value) {
  final species = value?.trim() ?? '';
  if (species.isEmpty) return 'Enter the species.';
  if (species.length > maxSpeciesLength) {
    return 'Use at most $maxSpeciesLength characters.';
  }
  return null;
}

/// Checks that an optional number, if filled in, is positive and up to [max].
String? validatePositiveNumber(String? value, {required double max}) {
  if (value == null || value.trim().isEmpty) return null;
  final number = parseDecimal(value);
  if (number == null) return 'Enter a valid number.';
  if (number <= 0) return 'Must be greater than zero.';
  if (number > max) return 'Must be at most ${max.round()}.';
  return null;
}

/// Checks that the time of the catch is not in the future.
String? validateCatchTime(DateTime time, DateTime now) {
  if (time.isAfter(now)) return 'The catch time cannot be in the future.';
  return null;
}

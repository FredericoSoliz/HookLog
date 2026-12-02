import '../../models/catch_entry.dart';

/// Search text and filters chosen on the catches list.
class CatchFilter {
  const CatchFilter({
    this.query = '',
    this.species,
    this.spotId,
    this.releasedOnly = false,
  });

  final String query;
  final String? species;
  final int? spotId;
  final bool releasedOnly;

  /// Whether any search text or filter is in use.
  bool get isActive =>
      query.trim().isNotEmpty ||
      species != null ||
      spotId != null ||
      releasedOnly;

  /// Returns a copy with new search text.
  CatchFilter withQuery(String query) => CatchFilter(
    query: query,
    species: species,
    spotId: spotId,
    releasedOnly: releasedOnly,
  );

  /// Returns a copy that keeps only [species], or any species when null.
  CatchFilter withSpecies(String? species) => CatchFilter(
    query: query,
    species: species,
    spotId: spotId,
    releasedOnly: releasedOnly,
  );

  /// Returns a copy that keeps only the spot [spotId], or any when null.
  CatchFilter withSpot(int? spotId) => CatchFilter(
    query: query,
    species: species,
    spotId: spotId,
    releasedOnly: releasedOnly,
  );

  /// Returns a copy with the released only filter switched.
  CatchFilter toggleReleased() => CatchFilter(
    query: query,
    species: species,
    spotId: spotId,
    releasedOnly: !releasedOnly,
  );

  /// Whether the catch passes the filters, matching the text against the
  /// species and the name of its spot.
  bool matches(CatchEntry entry, {String? spotName}) {
    if (releasedOnly && !entry.released) return false;
    if (spotId != null && entry.spotId != spotId) return false;
    if (species != null &&
        entry.species.toLowerCase() != species!.toLowerCase()) {
      return false;
    }
    final text = query.trim().toLowerCase();
    if (text.isEmpty) return true;
    return entry.species.toLowerCase().contains(text) ||
        (spotName?.toLowerCase().contains(text) ?? false);
  }
}

/// Catches of one calendar month with their totals.
class CatchMonth {
  const CatchMonth(this.month, this.catches);

  final DateTime month;
  final List<CatchEntry> catches;

  /// Sum of the known weights of the month, in kilograms.
  double get totalKg =>
      catches.fold(0, (sum, entry) => sum + (entry.weightKg ?? 0));
}

/// Groups catches by the local month they were caught in, keeping their order.
List<CatchMonth> groupByMonth(List<CatchEntry> catches) {
  final months = <CatchMonth>[];
  for (final entry in catches) {
    final local = entry.caughtAt.toLocal();
    final month = DateTime(local.year, local.month);
    if (months.isEmpty || months.last.month != month) {
      months.add(CatchMonth(month, []));
    }
    months.last.catches.add(entry);
  }
  return months;
}

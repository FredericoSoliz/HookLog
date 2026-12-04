import '../../models/catch_entry.dart';

/// Time span shown on the stats screen.
enum StatsPeriod {
  month('Month'),
  year('Year'),
  all('All');

  const StatsPeriod(this.label);

  final String label;
}

/// Number of catches of one species.
class SpeciesCount {
  const SpeciesCount(this.species, this.count);

  final String species;
  final int count;
}

/// Totals and records calculated from a list of catches.
class CatchStats {
  const CatchStats({
    required this.total,
    required this.totalWeightKg,
    required this.averageWeightKg,
    required this.releasedCount,
    required this.outings,
    required this.biggest,
    required this.bestSpotId,
    required this.bestSpotCount,
    required this.topSpecies,
  });

  final int total;
  final double totalWeightKg;
  final double? averageWeightKg;
  final int releasedCount;
  final int outings;
  final CatchEntry? biggest;
  final int? bestSpotId;
  final int bestSpotCount;
  final List<SpeciesCount> topSpecies;

  /// Share of catches that were released, from 0 to 1.
  double get releasedShare => total == 0 ? 0 : releasedCount / total;

  /// Average number of catches per outing.
  double get catchesPerOuting => outings == 0 ? 0 : total / outings;
}

/// Returns the catches of the current month, year or all time, by local date.
List<CatchEntry> catchesInPeriod(
  List<CatchEntry> catches,
  StatsPeriod period,
  DateTime now,
) {
  return catches.where((entry) {
    final local = entry.caughtAt.toLocal();
    return switch (period) {
      StatsPeriod.month => local.year == now.year && local.month == now.month,
      StatsPeriod.year => local.year == now.year,
      StatsPeriod.all => true,
    };
  }).toList();
}

/// Calculates totals, averages and records of the given catches.
CatchStats calculateStats(List<CatchEntry> catches, {int topLimit = 5}) {
  final weights = [
    for (final entry in catches)
      if (entry.weightKg != null) entry.weightKg!,
  ];
  final totalWeight = weights.fold<double>(0, (sum, kg) => sum + kg);
  final bestSpot = _bestSpot(catches);
  return CatchStats(
    total: catches.length,
    totalWeightKg: totalWeight,
    averageWeightKg: weights.isEmpty ? null : totalWeight / weights.length,
    releasedCount: catches.where((entry) => entry.released).length,
    outings: countOutings(catches),
    biggest: biggestCatch(catches),
    bestSpotId: bestSpot?.key,
    bestSpotCount: bestSpot?.value ?? 0,
    topSpecies: topSpecies(catches, limit: topLimit),
  );
}

/// Counts the different local days with at least one catch.
int countOutings(List<CatchEntry> catches) {
  final days = <DateTime>{};
  for (final entry in catches) {
    final local = entry.caughtAt.toLocal();
    days.add(DateTime(local.year, local.month, local.day));
  }
  return days.length;
}

/// Returns the heaviest catch, using the length to break ties or when no
/// catch has a weight, or null when no catch has a size.
CatchEntry? biggestCatch(List<CatchEntry> catches) {
  CatchEntry? biggest;
  for (final entry in catches) {
    if (entry.weightKg == null && entry.lengthCm == null) continue;
    if (biggest == null || _isBigger(entry, biggest)) biggest = entry;
  }
  return biggest;
}

/// Whether [a] weighs more than [b], or is longer when they weigh the same.
bool _isBigger(CatchEntry a, CatchEntry b) {
  final weightA = a.weightKg ?? 0;
  final weightB = b.weightKg ?? 0;
  if (weightA != weightB) return weightA > weightB;
  return (a.lengthCm ?? 0) > (b.lengthCm ?? 0);
}

/// Returns the id of the spot with most catches and that number, choosing
/// the lowest id on a tie, or null when no catch is linked to a spot.
MapEntry<int, int>? _bestSpot(List<CatchEntry> catches) {
  final counts = <int, int>{};
  for (final entry in catches) {
    final spotId = entry.spotId;
    if (spotId != null) counts[spotId] = (counts[spotId] ?? 0) + 1;
  }
  MapEntry<int, int>? best;
  for (final count in counts.entries) {
    if (best == null ||
        count.value > best.value ||
        (count.value == best.value && count.key < best.key)) {
      best = count;
    }
  }
  return best;
}

/// Returns the most caught species, ignoring case, from most to least caught
/// and then by name, keeping at most [limit].
List<SpeciesCount> topSpecies(List<CatchEntry> catches, {int limit = 5}) {
  final names = <String, String>{};
  final counts = <String, int>{};
  for (final entry in catches) {
    final key = entry.species.toLowerCase();
    names.putIfAbsent(key, () => entry.species);
    counts[key] = (counts[key] ?? 0) + 1;
  }
  final result = [
    for (final key in counts.keys) SpeciesCount(names[key]!, counts[key]!),
  ];
  result.sort((a, b) {
    final byCount = b.count.compareTo(a.count);
    if (byCount != 0) return byCount;
    return a.species.toLowerCase().compareTo(b.species.toLowerCase());
  });
  return result.take(limit).toList();
}

/// Counts the catches of each month of [year], from January to December.
List<int> catchesPerMonth(List<CatchEntry> catches, int year) {
  final counts = List<int>.filled(12, 0);
  for (final entry in catches) {
    final local = entry.caughtAt.toLocal();
    if (local.year == year) counts[local.month - 1]++;
  }
  return counts;
}

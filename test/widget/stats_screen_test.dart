import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooklog/core/utils/stats_calculator.dart';
import 'package:hooklog/core/utils/units.dart';
import 'package:hooklog/models/app_settings.dart';
import 'package:hooklog/models/catch_entry.dart';
import 'package:hooklog/models/spot.dart';
import 'package:hooklog/models/spot_type.dart';
import 'package:hooklog/screens/stats/records_card.dart';
import 'package:hooklog/screens/stats/top_species_card.dart';

import '../helpers/fake_repositories.dart';
import '../helpers/screen_size.dart';

final Spot aguda = Spot(
  id: 1,
  name: 'Aguda Beach',
  type: SpotType.beach,
  latitude: 41.05,
  longitude: -8.65,
  createdAt: DateTime.utc(2025, 1, 1),
);

/// Builds a catch at the given local time.
CatchEntry buildCatch(
  int id,
  String species,
  DateTime localTime, {
  double? weightKg,
  double? lengthCm,
  int? spotId,
  bool released = false,
}) {
  return CatchEntry(
    id: id,
    species: species,
    caughtAt: localTime.toUtc(),
    latitude: 41.05,
    longitude: -8.65,
    weightKg: weightKg,
    lengthCm: lengthCm,
    spotId: spotId,
    released: released,
  );
}

/// Two catches made today and one made a year ago.
List<CatchEntry> sampleCatches() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day, 0, 30);
  return [
    buildCatch(
      1,
      'Sea bass',
      today,
      weightKg: 2.4,
      lengthCm: 62,
      spotId: 1,
      released: true,
    ),
    buildCatch(2, 'Sea bream', today, weightKg: 1.6, spotId: 1),
    buildCatch(
      3,
      'Mackerel',
      DateTime(now.year - 1, 6, 10, 8),
      weightKg: 4,
      released: true,
    ),
  ];
}

/// Pumps the app and opens the Stats tab.
Future<void> openStats(
  WidgetTester tester, {
  List<CatchEntry>? catches,
  AppSettings settings = const AppSettings(),
}) async {
  useTallScreen(tester);
  await pumpHookLog(
    tester,
    catches: catches ?? sampleCatches(),
    spots: [aguda],
    settings: settings,
  );
  await tester.tap(find.text('Stats').last);
  await tester.pumpAndSettle();
}

/// Taps the period segment with the given label.
Future<void> choosePeriod(WidgetTester tester, StatsPeriod period) async {
  await tester.tap(
    find.descendant(
      of: find.byType(SegmentedButton<StatsPeriod>),
      matching: find.text(period.label),
    ),
  );
  await tester.pumpAndSettle();
}

/// Finds the value shown in the stat tile with the given label.
Finder tileValue(String label, String value) {
  return find.descendant(
    of: find.ancestor(of: find.text(label), matching: find.byType(Card)),
    matching: find.text(value),
  );
}

/// Finds a text inside the records card.
Finder inRecords(String text) {
  return find.descendant(
    of: find.byType(RecordsCard),
    matching: find.text(text),
  );
}

/// Returns the species listed in the most caught species card, in order.
List<String> speciesRows(WidgetTester tester) {
  final card = find.byType(TopSpeciesCard);
  return tester
      .widgetList<Text>(
        find.descendant(
          of: find.descendant(of: card, matching: find.byType(SizedBox)),
          matching: find.byType(Text),
        ),
      )
      .map((text) => text.data!)
      .where((data) => int.tryParse(data) == null)
      .toList();
}

void main() {
  testWidgets('shows the empty state without catches', (tester) async {
    await openStats(tester, catches: []);

    expect(find.text('No data yet'), findsOneWidget);
    expect(find.byType(SegmentedButton<StatsPeriod>), findsNothing);
  });

  testWidgets('opens the catch form from the empty state', (tester) async {
    await openStats(tester, catches: []);

    await tester.tap(find.text('Log a catch'));
    await tester.pumpAndSettle();

    expect(find.text('New catch'), findsOneWidget);
  });

  testWidgets('shows the totals of the year', (tester) async {
    await openStats(tester);

    expect(tileValue('Catches', '2'), findsOneWidget);
    expect(tileValue('Total weight', '4 kg'), findsOneWidget);
    expect(find.text('Average 2 kg'), findsOneWidget);
    expect(tileValue('Released', '50%'), findsOneWidget);
    expect(find.text('1 of 2 catches'), findsOneWidget);
    expect(tileValue('Outings', '1'), findsOneWidget);
    expect(find.text('2 catches per outing'), findsOneWidget);
  });

  testWidgets('shows the records of the year', (tester) async {
    await openStats(tester);

    expect(find.text('Biggest fish'), findsOneWidget);
    expect(inRecords('Sea bass'), findsOneWidget);
    expect(find.textContaining('2.4 kg · 62 cm'), findsOneWidget);
    expect(find.text('Aguda Beach'), findsOneWidget);
    expect(find.text('2 catches · 100% of the total'), findsOneWidget);
  });

  testWidgets('changes the totals with the period', (tester) async {
    await openStats(tester);

    await choosePeriod(tester, StatsPeriod.all);
    expect(tileValue('Catches', '3'), findsOneWidget);
    expect(inRecords('Mackerel'), findsOneWidget);
    expect(find.text('Aguda Beach'), findsOneWidget);

    await choosePeriod(tester, StatsPeriod.month);
    expect(tileValue('Catches', '2'), findsOneWidget);
  });

  testWidgets('says when the period has no catches', (tester) async {
    final lastYear = DateTime(DateTime.now().year - 1, 6, 10);
    await openStats(tester, catches: [buildCatch(1, 'Mackerel', lastYear)]);

    expect(find.text('No catches this year'), findsOneWidget);
    await choosePeriod(tester, StatsPeriod.month);
    expect(find.text('No catches this month'), findsOneWidget);
  });

  testWidgets('shows weights in the chosen unit', (tester) async {
    await openStats(
      tester,
      settings: const AppSettings(weightUnit: WeightUnit.lb),
    );

    expect(tileValue('Total weight', '8.82 lb'), findsOneWidget);
  });

  testWidgets('draws the catches of each month of this year', (tester) async {
    await openStats(tester);
    final now = DateTime.now();

    expect(find.text('Catches per month · ${now.year}'), findsOneWidget);
    final chart = tester.widget<BarChart>(find.byType(BarChart));
    final bars = chart.data.barGroups.map((g) => g.barRods.single.toY);
    expect(bars, hasLength(12));
    expect(bars.elementAt(now.month - 1), 2);
    expect(bars.reduce((a, b) => a + b), 2);
  });

  testWidgets('hides the monthly chart for one month', (tester) async {
    await openStats(tester);

    await choosePeriod(tester, StatsPeriod.month);

    expect(find.byType(BarChart), findsNothing);
  });

  testWidgets('lists the most caught species of the period', (tester) async {
    await openStats(tester);
    expect(find.text('Most caught species'), findsOneWidget);
    expect(speciesRows(tester), ['Sea bass', 'Sea bream']);

    await choosePeriod(tester, StatsPeriod.all);
    expect(speciesRows(tester), ['Mackerel', 'Sea bass', 'Sea bream']);
  });

  testWidgets('says when no catch has a size or a spot', (tester) async {
    await openStats(
      tester,
      catches: [buildCatch(1, 'Mackerel', DateTime.now())],
    );

    expect(tileValue('Total weight', '–'), findsOneWidget);
    expect(find.text('1 catch per outing'), findsOneWidget);
    expect(find.text('No sizes logged'), findsOneWidget);
    expect(find.text('No spot linked'), findsOneWidget);
    expect(find.text('No weights logged'), findsOneWidget);
  });
}

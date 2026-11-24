/// Kind of place where a fishing spot is located.
enum SpotType {
  beach('Beach'),
  rock('Rock'),
  pier('Pier'),
  river('River'),
  boat('Boat');

  const SpotType(this.label);

  final String label;
}

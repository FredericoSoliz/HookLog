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

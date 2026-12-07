import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Tile with the date and time of a catch that opens the pickers when tapped.
class CatchTimeTile extends StatelessWidget {
  const CatchTimeTile({
    super.key,
    required this.time,
    required this.onChanged,
    this.errorText,
  });

  final DateTime time;
  final ValueChanged<DateTime> onChanged;
  final String? errorText;

  /// Asks for a date and then a time, and reports the combined result.
  Future<void> _pick(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: time.isAfter(now) ? now : time,
      firstDate: DateTime(2000),
      lastDate: now,
    );
    if (date == null || !context.mounted) return;
    final clock = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(time),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (clock == null) return;
    onChanged(
      DateTime(date.year, date.month, date.day, clock.hour, clock.minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = errorText;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.event),
      title: const Text('Date and time'),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(DateFormat.yMMMd().add_Hm().format(time)),
          if (error != null)
            Text(error, style: TextStyle(color: theme.colorScheme.error)),
        ],
      ),
      trailing: const Icon(Icons.edit_calendar_outlined),
      onTap: () => _pick(context),
    );
  }
}

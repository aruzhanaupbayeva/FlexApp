import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/bookings_provider.dart';

/// AppBar icon with the number of booked workouts.
/// It is on Home, but changes when you book on the Details screen.
class BookingsBadge extends StatelessWidget {
  final VoidCallback onPressed;

  const BookingsBadge({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<BookingsProvider>().count;

    return IconButton(
      tooltip: 'My bookings',
      onPressed: onPressed,
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.event_available_outlined),
      ),
    );
  }
}

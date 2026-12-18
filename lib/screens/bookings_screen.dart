import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/fitness_class.dart';
import '../providers/bookings_provider.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/net_image.dart';

/// "My bookings" — saved on disk, so it works offline and after restart.
class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bookings = context.watch<BookingsProvider>();
    final items = bookings.items;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings'),
        actions: [
          if (items.isNotEmpty)
            IconButton(
              tooltip: 'Cancel all',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => context.read<BookingsProvider>().clear(),
            ),
        ],
      ),
      body: SafeArea(
        child: items.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.event_busy,
                        size: 64,
                        color: AppColors.purple,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No bookings yet',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Find a class in the schedule and book it',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.purple,
                        ),
                        onPressed: () => context.go('/schedule'),
                        child: const Text('Open Schedule'),
                      ),
                    ],
                  ),
                ),
              )
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final booking = items[index];
                            final item = booking.item;
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(10),
                                onTap: () =>
                                    context.push('/product/${item.id}'),
                                leading: SizedBox(
                                  width: 56,
                                  height: 56,
                                  child: NetImage(
                                    url: item.image,
                                    fallbackIcon: item.iconData,
                                    width: 56,
                                    height: 56,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                title: Text(
                                  item.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  '${formatDate(booking.date)}, ${item.time}\n'
                                  '${item.trainer}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                isThreeLine: true,
                                trailing: IconButton(
                                  tooltip: 'Cancel booking',
                                  icon: const Icon(Icons.close),
                                  onPressed: () => context
                                      .read<BookingsProvider>()
                                      .remove(item.id),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${bookings.count} workouts',
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                            Text(
                              'Total: ${formatTenge(bookings.totalPrice)}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

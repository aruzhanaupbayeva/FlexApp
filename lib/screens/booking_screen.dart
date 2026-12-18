import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/fitness_class.dart';
import '../models/payment_request.dart';
import '../providers/classes_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/net_image.dart';

/// "Confirm Booking": date, time, trainer and price before payment.
class BookingScreen extends StatefulWidget {
  final String classId;

  /// yyyy-mm-dd from the Schedule screen, or null → nearest class day.
  final String? date;

  const BookingScreen({super.key, required this.classId, this.date});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime? _date;

  static const serviceFee = 200.0;

  Future<void> _changeDate(FitnessClass item) async {
    final today = dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _date!,
      firstDate: today,
      lastDate: today.add(const Duration(days: 30)),
      // Only the days when this class takes place can be chosen.
      selectableDayPredicate: item.isOn,
    );
    if (!mounted || picked == null) return;
    setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) {
    final item = context.watch<ClassesProvider>().byId(widget.classId);
    if (item == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Confirm Booking')),
        body: const Center(child: Text('Workout not found')),
      );
    }

    _date ??= DateTime.tryParse(widget.date ?? '') ?? item.nextDate();

    // Premium members get group classes for free.
    final isPremium = context.watch<UserProvider>().membership == 'Premium';
    final classPrice = isPremium ? 0.0 : item.price;
    final total = classPrice + serviceFee;

    return Scaffold(
      appBar: AppBar(title: const Text('Confirm Booking'), centerTitle: true),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  decoration: BoxDecoration(
                    gradient: AppColors.brandGradient,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      NetImage(
                        url: item.image,
                        fallbackIcon: item.iconData,
                        width: 72,
                        height: 72,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${item.durationMin} min · ${item.level}',
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Booking Details',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Card(
                  margin: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.calendar_today,
                          color: AppColors.purple,
                        ),
                        title: const Text('Date'),
                        subtitle: Text(formatDate(_date!)),
                        trailing: TextButton(
                          onPressed: () => _changeDate(item),
                          child: const Text('Change'),
                        ),
                      ),
                      ListTile(
                        leading: const Icon(
                          Icons.schedule,
                          color: AppColors.purple,
                        ),
                        title: const Text('Time'),
                        subtitle: Text(item.time),
                      ),
                      ListTile(
                        leading: const Icon(
                          Icons.person_outline,
                          color: AppColors.purple,
                        ),
                        title: const Text('Trainer'),
                        subtitle: Text(item.trainer),
                      ),
                      const ListTile(
                        leading: Icon(
                          Icons.location_on_outlined,
                          color: AppColors.purple,
                        ),
                        title: Text('Location'),
                        subtitle: Text('Flex Fitness Club, Almaty'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Price Breakdown',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Card(
                  margin: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _PriceRow('Class price', item.priceLabel),
                        if (isPremium)
                          _PriceRow('Premium discount', '-${item.priceLabel}'),
                        _PriceRow('Service fee', formatTenge(serviceFee)),
                        const Divider(height: 24),
                        _PriceRow('Total', formatTenge(total), bold: true),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Free cancellation up to 2 hours before the class.',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: SizedBox(
            height: 54,
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.purple),
              onPressed: () => context.push(
                '/payment',
                extra: PaymentRequest.booking(
                  fitnessClass: item,
                  date: _date!,
                  total: total,
                ),
              ),
              child: const Text(
                'Proceed to Payment',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _PriceRow(this.label, this.value, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: bold ? 18 : 15,
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      color: bold ? AppColors.purple : null,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}

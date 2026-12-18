import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/fitness_class.dart';
import '../providers/bookings_provider.dart';
import '../providers/classes_provider.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/error_view.dart';

/// Class schedule: pick a day (next 14 days) and a category.
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  late DateTime _selectedDate = dateOnly(DateTime.now());
  String _category = 'All';

  List<DateTime> get _days {
    final today = dateOnly(DateTime.now());
    return List.generate(14, (i) => today.add(Duration(days: i)));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClassesProvider>();
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = max(16.0, (width - 720) / 2);

    final classes =
        provider.allClasses
            .where((c) => c.isOn(_selectedDate))
            .where((c) => _category == 'All' || c.category == _category)
            .toList()
          ..sort((a, b) => a.time.compareTo(b.time));

    return Scaffold(
      appBar: AppBar(title: const Text('Class Schedule'), centerTitle: true),
      body: SafeArea(
        child: Column(
          children: [
            // Days strip
            SizedBox(
              height: 84,
              child: ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: horizontal),
                scrollDirection: Axis.horizontal,
                itemCount: _days.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final day = _days[index];
                  final selected = isSameDay(day, _selectedDate);
                  return _DayChip(
                    date: day,
                    selected: selected,
                    onTap: () => setState(() => _selectedDate = day),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            // Category chips
            SizedBox(
              height: 44,
              child: ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: horizontal),
                scrollDirection: Axis.horizontal,
                itemCount: provider.categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = provider.categories[index];
                  return ChoiceChip(
                    label: Text(category),
                    selected: category == _category,
                    selectedColor: AppColors.purple,
                    labelStyle: TextStyle(
                      color: category == _category ? Colors.white : null,
                    ),
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _category = category),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(child: _buildList(provider, classes, horizontal)),
          ],
        ),
      ),
    );
  }

  Widget _buildList(
    ClassesProvider provider,
    List<FitnessClass> classes,
    double horizontal,
  ) {
    switch (provider.status) {
      case LoadStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case LoadStatus.error:
        return Center(
          child: ErrorView(
            message: provider.error ?? 'Unknown error',
            onRetry: () => context.read<ClassesProvider>().load(),
          ),
        );
      case LoadStatus.success:
        return RefreshIndicator(
          onRefresh: () => context.read<ClassesProvider>().refresh(),
          child: classes.isEmpty
              ? ListView(
                  children: const [
                    Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(child: Text('No classes on this day')),
                    ),
                  ],
                )
              : ListView.builder(
                  padding: EdgeInsets.fromLTRB(horizontal, 8, horizontal, 24),
                  itemCount: classes.length,
                  itemBuilder: (context, index) =>
                      _ScheduleCard(item: classes[index], date: _selectedDate),
                ),
        );
    }
  }
}

class _DayChip extends StatelessWidget {
  final DateTime date;
  final bool selected;
  final VoidCallback onTap;

  const _DayChip({
    required this.date,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 58,
        decoration: BoxDecoration(
          color: selected
              ? AppColors.purple
              : Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              weekdayShort(date),
              style: TextStyle(color: selected ? Colors.white70 : secondary),
            ),
            const SizedBox(height: 4),
            Text(
              '${date.day}',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: selected ? Colors.white : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  final FitnessClass item;
  final DateTime date;

  const _ScheduleCard({required this.item, required this.date});

  @override
  Widget build(BuildContext context) {
    final booking = context.watch<BookingsProvider>().bookingFor(item.id);
    final bookedThisDay = booking != null && isSameDay(booking.date, date);
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;
    final dateParam =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.purple.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    item.time,
                    style: const TextStyle(
                      color: AppColors.purple,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${item.trainer} · ${item.category}',
              style: TextStyle(color: secondary),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 14,
              runSpacing: 4,
              children: [
                _info(context, Icons.schedule, '${item.durationMin} min'),
                _info(context, Icons.groups_outlined, '${item.spots} spots'),
                _info(context, Icons.payments_outlined, item.priceLabel),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: bookedThisDay
                  ? OutlinedButton.icon(
                      onPressed: () => context.push('/product/${item.id}'),
                      icon: const Icon(Icons.check_circle, color: Colors.green),
                      label: const Text('Booked'),
                    )
                  : FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.purple,
                      ),
                      onPressed: () =>
                          context.push('/booking/${item.id}?date=$dateParam'),
                      child: const Text('Book Now'),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _info(BuildContext context, IconData icon, String text) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(color: color)),
      ],
    );
  }
}

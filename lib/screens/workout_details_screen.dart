import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/fitness_class.dart';
import '../providers/bookings_provider.dart';
import '../providers/classes_provider.dart';
import '../providers/favorites_provider.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/error_view.dart';
import '../widgets/net_image.dart';
import '../widgets/tag_chip.dart';

/// Opened from Home or by deep link `narxoz://store/product/<id>`.
class WorkoutDetailsScreen extends StatelessWidget {
  final String classId;

  const WorkoutDetailsScreen({super.key, required this.classId});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClassesProvider>();
    final item = provider.byId(classId);

    if (item != null) return _DetailsView(item: item);

    Widget body;
    if (provider.status == LoadStatus.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (provider.status == LoadStatus.error) {
      body = Center(
        child: ErrorView(
          message: provider.error ?? 'Unknown error',
          onRetry: () => context.read<ClassesProvider>().load(),
        ),
      );
    } else {
      body = const Center(child: Text('Workout not found'));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Class Details')),
      body: body,
    );
  }
}

class _DetailsView extends StatelessWidget {
  final FitnessClass item;

  const _DetailsView({required this.item});

  @override
  Widget build(BuildContext context) {
    final booking = context.watch<BookingsProvider>().bookingFor(item.id);
    final isFavorite = context.watch<FavoritesProvider>().isFavorite(item.id);
    final trainer = context.watch<ClassesProvider>().trainerById(
      item.trainerId,
    );
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppColors.darkBackground,
            foregroundColor: Colors.white,
            // Opened by deep link → there is no previous screen, go Home.
            leading: context.canPop()
                ? null
                : IconButton(
                    icon: const Icon(Icons.home_outlined),
                    onPressed: () => context.go('/'),
                  ),
            actions: [
              IconButton(
                onPressed: () =>
                    context.read<FavoritesProvider>().toggle(item.id),
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: Colors.pinkAccent,
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'class-image-${item.id}',
                child: NetImage(
                  url: item.image,
                  fallbackIcon: item.iconData,
                  width: double.infinity,
                  height: 280,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${item.schedule} · ${item.category}',
                        style: TextStyle(color: secondary),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          _Stat(
                            icon: Icons.schedule,
                            value: '${item.durationMin}',
                            label: 'min',
                          ),
                          _Stat(
                            icon: Icons.local_fire_department_outlined,
                            value: '${item.calories}',
                            label: 'kcal',
                          ),
                          _Stat(
                            icon: Icons.groups_outlined,
                            value: '${item.spots}',
                            label: 'spots',
                          ),
                          _Stat(
                            icon: Icons.signal_cellular_alt,
                            value: item.level.split(' ').first,
                            label: 'level',
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      // Trainer
                      Card(
                        margin: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ListTile(
                          onTap: trainer == null
                              ? null
                              : () => context.push('/trainer/${trainer.id}'),
                          leading: SizedBox(
                            width: 48,
                            height: 48,
                            child: NetImage(
                              url: trainer?.image ?? '',
                              fallbackIcon: Icons.person,
                              width: 48,
                              height: 48,
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          title: Text(
                            item.trainer,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(trainer?.specialty ?? 'Trainer'),
                          trailing: trainer == null
                              ? null
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      color: Colors.amber,
                                      size: 20,
                                    ),
                                    Text(trainer.rating.toStringAsFixed(1)),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'About This Class',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${item.description}. Join this session at Flex Fitness '
                        'Club and work towards your fitness goals.',
                        style: TextStyle(color: secondary, height: 1.5),
                      ),
                      if (item.gains.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        const Text(
                          "What You'll Gain",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final gain in item.gains)
                              TagChip(gain, icon: Icons.check),
                          ],
                        ),
                      ],
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking == null ? 'Price' : 'Booked for',
                      style: TextStyle(color: secondary),
                    ),
                    Text(
                      booking == null
                          ? item.priceLabel
                          : '${formatDate(booking.date)}, ${item.time}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.purple,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                height: 50,
                child: booking == null
                    ? FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.purple,
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                        ),
                        onPressed: () => context.push('/booking/${item.id}'),
                        child: const Text('Book Now'),
                      )
                    : OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                        ),
                        onPressed: () {
                          // read: we only call a method, no need to listen here.
                          context.read<BookingsProvider>().remove(item.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Booking cancelled.')),
                          );
                        },
                        child: const Text('Cancel Booking'),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _Stat({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Column(
            children: [
              Icon(icon, color: AppColors.purple, size: 22),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

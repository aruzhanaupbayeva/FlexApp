import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/trainer.dart';
import '../providers/classes_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/class_card.dart';
import '../widgets/error_view.dart';
import '../widgets/net_image.dart';

/// Trainer page: photo, rating, experience and the classes they lead.
class TrainerScreen extends StatelessWidget {
  final String trainerId;

  const TrainerScreen({super.key, required this.trainerId});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClassesProvider>();
    final trainer = provider.trainerById(trainerId);

    if (trainer == null) {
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
        body = const Center(child: Text('Trainer not found'));
      }
      return Scaffold(
        appBar: AppBar(title: const Text('Trainer')),
        body: body,
      );
    }

    final classes = provider.allClasses
        .where((c) => c.trainerId == trainer.id)
        .toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: AppColors.darkBackground,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'trainer-${trainer.id}',
                child: NetImage(
                  url: trainer.image,
                  fallbackIcon: Icons.person,
                  width: double.infinity,
                  height: 320,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: _TrainerInfo(
                    trainer: trainer,
                    classCount: classes.length,
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            sliver: SliverList.builder(
              itemCount: classes.length,
              itemBuilder: (context, index) {
                final item = classes[index];
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: ClassCard(
                      item: item,
                      onTap: () => context.push('/product/${item.id}'),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TrainerInfo extends StatelessWidget {
  final Trainer trainer;
  final int classCount;

  const _TrainerInfo({required this.trainer, required this.classCount});

  @override
  Widget build(BuildContext context) {
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          trainer.name,
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(trainer.specialty, style: TextStyle(color: secondary)),
        const SizedBox(height: 18),
        Row(
          children: [
            _InfoBox(
              icon: Icons.star_rounded,
              iconColor: Colors.amber,
              value: trainer.rating.toStringAsFixed(1),
              label: 'Rating',
            ),
            _InfoBox(
              icon: Icons.workspace_premium_outlined,
              value: '${trainer.experienceYears}',
              label: 'Years',
            ),
            _InfoBox(
              icon: Icons.fitness_center,
              value: '$classCount',
              label: 'Classes',
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Text(
          'About',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          '${trainer.name} is a certified Flex Fitness Club coach with '
          '${trainer.experienceYears} years of experience in '
          '${trainer.specialty.toLowerCase()}. Classes are friendly for '
          'every level: the coach watches your technique and helps you '
          'reach your goals safely.',
          style: TextStyle(color: secondary, height: 1.5),
        ),
        const SizedBox(height: 20),
        Text(
          classCount == 0 ? 'No classes yet' : 'Classes',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _InfoBox extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _InfoBox({
    required this.icon,
    required this.value,
    required this.label,
    this.iconColor = AppColors.purple,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Icon(icon, color: iconColor),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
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

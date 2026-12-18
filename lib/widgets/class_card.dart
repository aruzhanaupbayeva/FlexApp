import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/fitness_class.dart';
import '../providers/favorites_provider.dart';
import '../theme/app_theme.dart';
import 'net_image.dart';

/// Class in the "Popular Classes" list: photo, name, trainer, price.
class ClassCard extends StatelessWidget {
  final FitnessClass item;
  final VoidCallback onTap;

  const ClassCard({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // watch: inside build — the heart redraws when favorites change.
    final isFavorite = context.watch<FavoritesProvider>().isFavorite(item.id);
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              // Same tag as on the Details screen → Hero animation.
              Hero(
                tag: 'class-image-${item.id}',
                child: NetImage(
                  url: item.image,
                  fallbackIcon: item.iconData,
                  width: 84,
                  height: 84,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${item.trainer} · ${item.level}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: secondary, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      children: [
                        _Meta(
                          icon: Icons.schedule,
                          text: '${item.durationMin} min',
                        ),
                        _Meta(
                          icon: Icons.local_fire_department_outlined,
                          text: '${item.calories} kcal',
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.priceLabel,
                      style: const TextStyle(
                        color: AppColors.purple,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Favorite',
                // read: inside a click handler — no rebuild needed here.
                onPressed: () =>
                    context.read<FavoritesProvider>().toggle(item.id),
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.pinkAccent : secondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Meta({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 3),
        Text(text, style: TextStyle(fontSize: 12, color: color)),
      ],
    );
  }
}

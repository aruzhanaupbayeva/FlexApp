import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/classes_provider.dart';
import '../providers/favorites_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/class_card.dart';
import '../widgets/error_view.dart';

/// Favorite classes. Swipe left or tap the heart to remove.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClassesProvider>();
    final favorites = context.watch<FavoritesProvider>();
    final items = provider.allClasses
        .where((c) => favorites.isFavorite(c.id))
        .toList();

    Widget body;
    if (favorites.count == 0) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.favorite_border,
                size: 64,
                color: Colors.pinkAccent,
              ),
              const SizedBox(height: 12),
              const Text(
                'No favorites yet',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'Tap the heart on a class to save it here',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.purple,
                ),
                onPressed: () => context.go('/'),
                child: const Text('Explore Classes'),
              ),
            ],
          ),
        ),
      );
    } else if (provider.status == LoadStatus.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (provider.status == LoadStatus.error) {
      body = Center(
        child: ErrorView(
          message: provider.error ?? 'Unknown error',
          onRetry: () => context.read<ClassesProvider>().load(),
        ),
      );
    } else {
      body = Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return Dismissible(
                key: ValueKey('favorite-${item.id}'),
                direction: DismissDirection.endToStart,
                background: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 24),
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(Icons.delete_outline, color: Colors.white),
                ),
                onDismissed: (_) {
                  final favoritesProvider = context.read<FavoritesProvider>();
                  favoritesProvider.remove(item.id);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text('${item.name} removed from favorites'),
                        action: SnackBarAction(
                          label: 'Undo',
                          onPressed: () => favoritesProvider.toggle(item.id),
                        ),
                      ),
                    );
                },
                child: ClassCard(
                  item: item,
                  onTap: () => context.push('/product/${item.id}'),
                ),
              );
            },
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        actions: [
          if (favorites.count > 0)
            IconButton(
              tooltip: 'Remove all',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirmClear(context),
            ),
        ],
      ),
      body: SafeArea(child: body),
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final favorites = context.read<FavoritesProvider>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove all favorites?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok == true) await favorites.clear();
  }
}

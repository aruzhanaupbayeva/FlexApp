import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/classes_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/bookings_badge.dart';
import '../widgets/check_in_card.dart';
import '../widgets/class_card.dart';
import '../widgets/error_view.dart';
import '../widgets/plan_card.dart';
import '../widgets/section_header.dart';
import '../widgets/trainer_card.dart';

/// Home dashboard: check-in, banner, search, popular classes,
/// top trainers and membership plans.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  /// Debounce: the list is filtered only when the user stops typing
  /// for 400 ms, not on every key press.
  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      context.read<ClassesProvider>().search(value);
    });
    setState(() {}); // shows / hides the clear button
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    context.read<ClassesProvider>().search('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClassesProvider>();
    final userName = context.watch<UserProvider>().name;
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;

    // On tablets the content stays in the middle with max width 720.
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = max(16.0, (width - 720) / 2);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => context.read<ClassesProvider>().refresh(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 0),
                sliver: SliverList.list(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'FLEXAPP',
                                style: TextStyle(
                                  color: AppColors.purple,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 3,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Hello, $userName!',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Ready for your next workout?',
                                style: TextStyle(color: secondary),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Favorites',
                          onPressed: () => context.push('/favorites'),
                          icon: const Icon(Icons.favorite_border),
                        ),
                        BookingsBadge(
                          onPressed: () => context.push('/bookings'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    CheckInCard(onScan: () => context.push('/scan')),
                    const SizedBox(height: 16),
                    const _BookBanner(),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _searchController,
                      onChanged: _onSearchChanged,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Search workout, category or trainer',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: _clearSearch,
                              ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ..._buildContent(provider, horizontal),
            ],
          ),
        ),
      ),
    );
  }

  /// 3 UI states: loading → success content → error with Retry.
  List<Widget> _buildContent(ClassesProvider provider, double horizontal) {
    switch (provider.status) {
      case LoadStatus.loading:
        return const [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
        ];
      case LoadStatus.error:
        return [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: ErrorView(
                message: provider.error ?? 'Unknown error',
                onRetry: () => context.read<ClassesProvider>().load(),
              ),
            ),
          ),
        ];
      case LoadStatus.success:
        final items = provider.classes;
        final isSearching = provider.query.isNotEmpty;
        final padding = EdgeInsets.symmetric(horizontal: horizontal);

        return [
          SliverPadding(
            padding: padding,
            sliver: SliverToBoxAdapter(
              child: SectionHeader(
                title: isSearching ? 'Results' : 'Popular Classes',
                onSeeAll: isSearching ? null : () => context.go('/schedule'),
              ),
            ),
          ),
          if (items.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: Text('Nothing found')),
              ),
            )
          else
            SliverPadding(
              padding: padding,
              sliver: SliverList.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return ClassCard(
                    item: item,
                    onTap: () => context.push('/product/${item.id}'),
                  );
                },
              ),
            ),
          if (!isSearching) ...[
            SliverPadding(
              padding: padding,
              sliver: const SliverToBoxAdapter(
                child: SectionHeader(title: 'Top Trainers'),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 215,
                child: ListView.builder(
                  padding: padding,
                  scrollDirection: Axis.horizontal,
                  itemCount: provider.trainers.length,
                  itemBuilder: (context, index) {
                    final trainer = provider.trainers[index];
                    return TrainerCard(
                      trainer: trainer,
                      onTap: () => context.push('/trainer/${trainer.id}'),
                    );
                  },
                ),
              ),
            ),
            SliverPadding(
              padding: padding,
              sliver: SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'Membership Plans',
                  onSeeAll: () => context.push('/memberships'),
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(horizontal, 0, horizontal, 24),
              sliver: SliverToBoxAdapter(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final plan in provider.plans) ...[
                      Expanded(
                        child: PlanCard(
                          plan: plan,
                          compact: true,
                          onTap: () => context.push('/memberships'),
                        ),
                      ),
                      if (plan != provider.plans.last)
                        const SizedBox(width: 12),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ];
    }
  }
}

class _BookBanner extends StatelessWidget {
  const _BookBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 150),
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          const Positioned(
            right: 15,
            bottom: 12,
            child: Icon(Icons.fitness_center, size: 75, color: Colors.white24),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Book Your Next\nWorkout',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'New classes every day. Pick yours!',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.purpleDark,
                  ),
                  onPressed: () => context.go('/schedule'),
                  child: const Text('View Schedule'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../providers/bookings_provider.dart';
import '../providers/check_in_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    final isDark = context.watch<ThemeProvider>().isDark;
    final bookings = context.watch<BookingsProvider>();
    final favoritesCount = context.watch<FavoritesProvider>().count;
    final locker = context.watch<CheckInProvider>().lockerNumber;
    final upcoming = bookings.items.take(3).toList();

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Purple header
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                child: Column(
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Profile',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    CircleAvatar(
                      radius: 42,
                      backgroundColor: Colors.white,
                      child: Text(
                        user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: AppColors.purple,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      user.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        user.membership == null
                            ? 'No membership yet'
                            : '${user.membership} Member',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        _StatBox(
                          icon: Icons.event_available_outlined,
                          value: '${bookings.count}',
                          label: 'Bookings',
                          onTap: () => context.push('/bookings'),
                        ),
                        _StatBox(
                          icon: Icons.favorite_border,
                          value: '$favoritesCount',
                          label: 'Favorites',
                          onTap: () => context.push('/favorites'),
                        ),
                        _StatBox(
                          icon: Icons.lock_outline,
                          value: locker == null ? '—' : '$locker',
                          label: 'Locker',
                          // No locker yet → open the QR scanner to get one.
                          onTap: locker == null
                              ? () => context.push('/scan')
                              : null,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Upcoming Sessions',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.push('/bookings'),
                          child: const Text('See all'),
                        ),
                      ],
                    ),
                    if (upcoming.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text('No upcoming sessions'),
                      ),
                    for (final booking in upcoming)
                      Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: ListTile(
                          onTap: () =>
                              context.push('/product/${booking.item.id}'),
                          leading: Icon(
                            booking.item.iconData,
                            color: AppColors.purple,
                          ),
                          title: Text(booking.item.name),
                          subtitle: Text(
                            '${formatDate(booking.date)}, ${booking.item.time}',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                        ),
                      ),
                    const SizedBox(height: 12),
                    // Personal club pass. Card number is kept in secure storage.
                    _MemberPass(card: user.memberCard ?? 'FLEX-GUEST'),
                    const SizedBox(height: 12),
                    Card(
                      margin: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(
                              Icons.workspace_premium_outlined,
                            ),
                            title: const Text('Membership'),
                            subtitle: Text(user.membership ?? 'Choose a plan'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => context.push('/memberships'),
                          ),
                          SwitchListTile(
                            secondary: Icon(
                              isDark ? Icons.dark_mode : Icons.light_mode,
                            ),
                            title: const Text('Dark mode'),
                            value: isDark,
                            onChanged: (_) =>
                                context.read<ThemeProvider>().toggle(),
                          ),
                          ListTile(
                            leading: const Icon(Icons.event_available_outlined),
                            title: const Text('My bookings'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => context.push('/bookings'),
                          ),
                          ListTile(
                            leading: const Icon(Icons.favorite_border),
                            title: const Text('Favorites'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => context.push('/favorites'),
                          ),
                          ListTile(
                            leading: const Icon(
                              Icons.logout,
                              color: Colors.redAccent,
                            ),
                            title: const Text(
                              'Log out',
                              style: TextStyle(color: Colors.redAccent),
                            ),
                            // After logout the router opens Login itself.
                            onTap: () => context.read<UserProvider>().logout(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final VoidCallback? onTap;

  const _StatBox({
    required this.icon,
    required this.value,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              children: [
                Icon(icon, color: AppColors.purple, size: 22),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.purple,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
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

class _MemberPass extends StatelessWidget {
  final String card;

  const _MemberPass({required this.card});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: QrImageView(
                data: card,
                size: 96,
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Member Pass',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Show this code to the security',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    card,
                    style: const TextStyle(
                      letterSpacing: 2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

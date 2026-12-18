import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'providers/bookings_provider.dart';
import 'providers/check_in_provider.dart';
import 'providers/classes_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/user_provider.dart';
import 'router/app_router.dart';
import 'services/api_service.dart';
import 'services/secure_storage_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Everything saved on disk is loaded BEFORE runApp():
  // theme, user, bookings, favorites, locker.
  final storage = await StorageService.create();
  final themeProvider = ThemeProvider(storage);
  final userProvider = UserProvider(storage, SecureStorageService());
  await userProvider.loadSecureData();

  runApp(
    FlexApp(
      storage: storage,
      api: ApiService(),
      themeProvider: themeProvider,
      userProvider: userProvider,
    ),
  );
}

class FlexApp extends StatefulWidget {
  final StorageService storage;
  final ApiService api;
  final ThemeProvider themeProvider;
  final UserProvider userProvider;

  const FlexApp({
    super.key,
    required this.storage,
    required this.api,
    required this.themeProvider,
    required this.userProvider,
  });

  @override
  State<FlexApp> createState() => _FlexAppState();
}

class _FlexAppState extends State<FlexApp> {
  // Router is created once, not on every rebuild.
  late final GoRouter _router = createRouter(widget.userProvider);

  @override
  Widget build(BuildContext context) {
    // One centralized store for the whole app.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: widget.themeProvider),
        ChangeNotifierProvider.value(value: widget.userProvider),
        ChangeNotifierProvider(
          create: (_) => ClassesProvider(widget.api)..load(),
        ),
        ChangeNotifierProvider(
          create: (_) => BookingsProvider(widget.storage),
        ),
        ChangeNotifierProvider(
          create: (_) => FavoritesProvider(widget.storage),
        ),
        ChangeNotifierProvider(
          create: (_) => CheckInProvider(widget.api, widget.storage),
        ),
      ],
      child: Builder(
        builder: (context) {
          final themeMode = context.watch<ThemeProvider>().themeMode;
          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: 'FlexApp',
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../services/storage_service.dart';

/// Dark / light theme. The initial value is read from disk in main()
/// BEFORE runApp(), so the app never "blinks" with the wrong theme.
class ThemeProvider extends ChangeNotifier {
  final StorageService _storage;
  bool _isDark;

  ThemeProvider(this._storage) : _isDark = _storage.isDarkMode;

  bool get isDark => _isDark;
  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  Future<void> toggle() async {
    _isDark = !_isDark;
    notifyListeners();
    await _storage.setDarkMode(_isDark);
  }
}

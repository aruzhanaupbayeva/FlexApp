import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/booking.dart';

/// Everything that must survive "kill app & restart" is saved here.
/// SharedPreferences is created once in main() before runApp().
class StorageService {
  static const _keyDarkMode = 'is_dark_mode';
  static const _keyUserName = 'user_name';
  static const _keyUserEmail = 'user_email';
  static const _keyBookings = 'bookings';
  static const _keyFavorites = 'favorites';
  static const _keyLocker = 'locker_number';
  static const _keyCheckInTime = 'check_in_time';
  static const _keyOnboarding = 'onboarding_seen';
  static const _keyMembership = 'membership';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  // Theme
  bool get isDarkMode => _prefs.getBool(_keyDarkMode) ?? true;
  Future<void> setDarkMode(bool value) => _prefs.setBool(_keyDarkMode, value);

  // User
  String? get userName => _prefs.getString(_keyUserName);
  String? get userEmail => _prefs.getString(_keyUserEmail);

  Future<void> saveUser(String name, String email) async {
    await _prefs.setString(_keyUserName, name);
    await _prefs.setString(_keyUserEmail, email);
  }

  Future<void> clearUser() async {
    await _prefs.remove(_keyUserName);
    await _prefs.remove(_keyUserEmail);
  }

  // Onboarding is shown only on the first launch.
  bool get onboardingSeen => _prefs.getBool(_keyOnboarding) ?? false;
  Future<void> setOnboardingSeen() => _prefs.setBool(_keyOnboarding, true);

  // Active membership plan name (Basic / Premium).
  String? get membership => _prefs.getString(_keyMembership);
  Future<void> saveMembership(String? name) => name == null
      ? _prefs.remove(_keyMembership)
      : _prefs.setString(_keyMembership, name);

  // Bookings: full objects are saved, so "My bookings" works offline too.
  List<Booking> get bookings {
    final raw = _prefs.getString(_keyBookings);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Booking.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveBookings(List<Booking> items) {
    final raw = jsonEncode(items.map((e) => e.toJson()).toList());
    return _prefs.setString(_keyBookings, raw);
  }

  // Favorites: only ids are needed.
  Set<String> get favorites =>
      (_prefs.getStringList(_keyFavorites) ?? []).toSet();

  Future<void> saveFavorites(Set<String> ids) =>
      _prefs.setStringList(_keyFavorites, ids.toList());

  // Check-in & locker
  int? get lockerNumber => _prefs.getInt(_keyLocker);

  DateTime? get checkInTime {
    final raw = _prefs.getString(_keyCheckInTime);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> saveCheckIn(int locker, DateTime time) async {
    await _prefs.setInt(_keyLocker, locker);
    await _prefs.setString(_keyCheckInTime, time.toIso8601String());
  }

  Future<void> clearCheckIn() async {
    await _prefs.remove(_keyLocker);
    await _prefs.remove(_keyCheckInTime);
  }
}

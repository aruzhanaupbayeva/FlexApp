import 'package:flutter/foundation.dart';

import '../services/secure_storage_service.dart';
import '../services/storage_service.dart';

/// Member of the club: onboarding, login / registration, membership plan.
/// The router listens to this provider and opens the right screen.
class UserProvider extends ChangeNotifier {
  final StorageService _storage;
  final SecureStorageService _secure;

  String? _name;
  String? _email;
  String? _memberCard;
  String? _membership;
  bool _onboardingSeen;

  UserProvider(this._storage, this._secure)
      : _name = _storage.userName,
        _email = _storage.userEmail,
        _membership = _storage.membership,
        _onboardingSeen = _storage.onboardingSeen;

  String get name => _name ?? 'Athlete';
  String get email => _email ?? '';
  String? get memberCard => _memberCard;
  String? get membership => _membership;
  bool get isRegistered => _name != null;
  bool get onboardingSeen => _onboardingSeen;

  /// Called in main() before runApp(): the card number is read from the
  /// encrypted storage.
  Future<void> loadSecureData() async {
    _memberCard = await _secure.readMemberCard();
  }

  Future<void> completeOnboarding() async {
    _onboardingSeen = true;
    notifyListeners();
    await _storage.setOnboardingSeen();
  }

  Future<void> register(String name, String email) async {
    _name = name.trim();
    _email = email.trim();
    await _storage.saveUser(_name!, _email!);
    _memberCard = await _secure.readMemberCard() ??
        await _secure.createMemberCard();
    notifyListeners();
  }

  /// Demo login (there is no real auth server): the name is taken from
  /// the email, e.g. aruzhan@mail.com → Aruzhan.
  Future<void> login(String email) async {
    final prefix = email.trim().split('@').first;
    final name = prefix.isEmpty
        ? 'Athlete'
        : prefix[0].toUpperCase() + prefix.substring(1);
    await register(name, email);
  }

  Future<void> setMembership(String planName) async {
    _membership = planName;
    notifyListeners();
    await _storage.saveMembership(planName);
  }

  Future<void> logout() async {
    _name = null;
    _email = null;
    _memberCard = null;
    _membership = null;
    await _storage.clearUser();
    await _storage.saveMembership(null);
    await _secure.deleteMemberCard();
    notifyListeners();
  }
}

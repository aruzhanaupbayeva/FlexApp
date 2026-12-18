import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Sensitive data (club card number) is encrypted:
/// iOS Keychain / Android KeyStore via flutter_secure_storage.
class SecureStorageService {
  static const _keyMemberCard = 'member_card_id';

  final FlutterSecureStorage _storage;

  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  Future<String?> readMemberCard() async {
    try {
      return await _storage.read(key: _keyMemberCard);
    } catch (_) {
      return null;
    }
  }

  /// Creates a card number like FLEX-482913 and saves it encrypted.
  Future<String> createMemberCard() async {
    final number = 100000 + Random().nextInt(900000);
    final cardId = 'FLEX-$number';
    try {
      await _storage.write(key: _keyMemberCard, value: cardId);
    } catch (_) {
      // Secure storage is not available on this platform — keep it in memory.
    }
    return cardId;
  }

  Future<void> deleteMemberCard() async {
    try {
      await _storage.delete(key: _keyMemberCard);
    } catch (_) {}
  }
}

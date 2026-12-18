import 'dart:math';

import 'package:flutter/foundation.dart';

import '../services/api_service.dart';
import '../services/storage_service.dart';

/// Entering the club by QR code.
/// 1. The member scans the QR code at the reception.
/// 2. The app loads the lockers from the API and gives a random free one.
/// 3. The locker number is saved, so it is still shown after restart.
class CheckInProvider extends ChangeNotifier {
  /// Text inside the QR code that hangs at the club entrance.
  static const clubQrCode = 'FLEXAPP-CHECKIN-CLUB1';

  final ApiService _api;
  final StorageService _storage;

  int? _lockerNumber;
  DateTime? _checkedInAt;
  bool _isLoading = false;
  String? _error;

  CheckInProvider(this._api, this._storage)
      : _lockerNumber = _storage.lockerNumber,
        _checkedInAt = _storage.checkInTime;

  int? get lockerNumber => _lockerNumber;
  DateTime? get checkedInAt => _checkedInAt;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isInClub => _lockerNumber != null;

  /// Returns true if the check-in was successful.
  Future<bool> checkIn(String qrData) async {
    if (qrData.trim() != clubQrCode) {
      _error = 'This is not a FlexApp entrance QR code';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final lockers = await _api.fetchLockers();
      final free = lockers.where((l) => l.isFree).toList();
      if (free.isEmpty) {
        _error = 'All lockers are busy, please ask the reception';
        return false;
      }
      final locker = free[Random().nextInt(free.length)];
      _lockerNumber = locker.number;
      _checkedInAt = DateTime.now();
      await _storage.saveCheckIn(_lockerNumber!, _checkedInAt!);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> checkOut() async {
    _lockerNumber = null;
    _checkedInAt = null;
    _error = null;
    notifyListeners();
    await _storage.clearCheckIn();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

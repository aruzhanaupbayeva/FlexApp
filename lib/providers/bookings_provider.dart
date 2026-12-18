import 'package:flutter/foundation.dart';

import '../models/booking.dart';
import '../models/fitness_class.dart';
import '../services/storage_service.dart';

/// "My bookings" — the cart of the fitness app.
/// Booking on the Details screen instantly updates the badge on Home.
class BookingsProvider extends ChangeNotifier {
  final StorageService _storage;
  final List<Booking> _items;

  BookingsProvider(this._storage) : _items = _storage.bookings;

  /// Sorted by date: the nearest session first.
  List<Booking> get items {
    final list = [..._items];
    list.sort((a, b) => a.date.compareTo(b.date));
    return List.unmodifiable(list);
  }

  int get count => _items.length;
  double get totalPrice => _items.fold(0, (sum, b) => sum + b.item.price);

  bool isBooked(String classId) => _items.any((b) => b.item.id == classId);

  Booking? bookingFor(String classId) {
    for (final b in _items) {
      if (b.item.id == classId) return b;
    }
    return null;
  }

  /// One booking per class: booking again only changes the date.
  Future<void> add(FitnessClass item, DateTime date) async {
    _items.removeWhere((b) => b.item.id == item.id);
    _items.add(Booking(item: item, date: date));
    notifyListeners();
    await _storage.saveBookings(_items);
  }

  Future<void> remove(String classId) async {
    _items.removeWhere((b) => b.item.id == classId);
    notifyListeners();
    await _storage.saveBookings(_items);
  }

  Future<void> clear() async {
    _items.clear();
    notifyListeners();
    await _storage.saveBookings(_items);
  }
}

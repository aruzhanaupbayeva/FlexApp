import 'package:flutter/foundation.dart';

import '../services/storage_service.dart';

/// Favorite workouts (heart icon). Saved on disk.
class FavoritesProvider extends ChangeNotifier {
  final StorageService _storage;
  final Set<String> _ids;

  FavoritesProvider(this._storage) : _ids = _storage.favorites;

  int get count => _ids.length;
  Set<String> get ids => Set.unmodifiable(_ids);
  bool isFavorite(String id) => _ids.contains(id);

  Future<void> toggle(String id) async {
    if (!_ids.remove(id)) _ids.add(id);
    notifyListeners();
    await _storage.saveFavorites(_ids);
  }

  Future<void> remove(String id) async {
    _ids.remove(id);
    notifyListeners();
    await _storage.saveFavorites(_ids);
  }

  Future<void> clear() async {
    _ids.clear();
    notifyListeners();
    await _storage.saveFavorites(_ids);
  }
}

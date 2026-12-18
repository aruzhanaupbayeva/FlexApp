import 'package:flutter/foundation.dart';

import '../models/fitness_class.dart';
import '../models/membership_plan.dart';
import '../models/trainer.dart';
import '../services/api_service.dart';

enum LoadStatus { loading, success, error }

/// Club data from the REST API: classes, trainers, membership plans.
/// UI shows 3 states: loading spinner → content → error with Retry.
class ClassesProvider extends ChangeNotifier {
  final ApiService _api;

  ClassesProvider(this._api);

  LoadStatus _status = LoadStatus.loading;
  List<FitnessClass> _classes = [];
  List<Trainer> _trainers = [];
  List<MembershipPlan> _plans = [];
  String? _error;
  String _query = '';

  LoadStatus get status => _status;
  String? get error => _error;
  String get query => _query;
  List<FitnessClass> get allClasses => List.unmodifiable(_classes);
  List<Trainer> get trainers => List.unmodifiable(_trainers);
  List<MembershipPlan> get plans => List.unmodifiable(_plans);

  /// Categories for the filter chips on the Schedule screen.
  List<String> get categories => [
    'All',
    ...{for (final c in _classes) c.category},
  ];

  /// The list filtered by the search query (name, category or trainer).
  List<FitnessClass> get classes {
    if (_query.isEmpty) return _classes;
    final q = _query.toLowerCase();
    return _classes
        .where(
          (c) =>
              c.name.toLowerCase().contains(q) ||
              c.category.toLowerCase().contains(q) ||
              c.trainer.toLowerCase().contains(q),
        )
        .toList();
  }

  FitnessClass? byId(String id) {
    for (final c in _classes) {
      if (c.id == id) return c;
    }
    return null;
  }

  Trainer? trainerById(String id) {
    for (final t in _trainers) {
      if (t.id == id) return t;
    }
    return null;
  }

  Future<void> load() async {
    _status = LoadStatus.loading;
    _error = null;
    notifyListeners();
    await _fetch();
  }

  /// Pull-to-refresh: keeps the old data on screen while loading.
  Future<void> refresh() => _fetch();

  Future<void> _fetch() async {
    try {
      // Three requests at the same time.
      final results = await Future.wait([
        _api.fetchClasses(),
        _api.fetchTrainers(),
        _api.fetchMemberships(),
      ]);
      _classes = results[0] as List<FitnessClass>;
      _trainers = results[1] as List<Trainer>;
      _plans = results[2] as List<MembershipPlan>;
      _status = LoadStatus.success;
      _error = null;
    } catch (e) {
      _error = e.toString();
      if (_classes.isEmpty) _status = LoadStatus.error;
    }
    notifyListeners();
  }

  /// Called from the search field after the debounce delay.
  void search(String query) {
    final value = query.trim();
    if (value == _query) return;
    _query = value;
    notifyListeners();
  }
}

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/fitness_class.dart';
import '../models/locker.dart';
import '../models/membership_plan.dart';
import '../models/trainer.dart';

class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

/// Talks to the cloud REST API.
///
/// Main server: My JSON Server, which turns `db.json` from this GitHub repo
/// into a REST API (`/classes`, `/trainers`, `/memberships`, `/lockers`).
/// If it is down, the same `db.json` is read from GitHub directly.
class ApiService {
  static const _baseUrl =
      'https://my-json-server.typicode.com/aruzhanaupbayeva/FlexApp';
  static const _mirrorUrl =
      'https://raw.githubusercontent.com/aruzhanaupbayeva/FlexApp/main/db.json';
  static const _timeout = Duration(seconds: 10);

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<FitnessClass>> fetchClasses() async {
    final list = await _getList('classes');
    return list
        .map((item) => FitnessClass.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Trainer>> fetchTrainers() async {
    final list = await _getList('trainers');
    return list
        .map((item) => Trainer.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<MembershipPlan>> fetchMemberships() async {
    final list = await _getList('memberships');
    return list
        .map((item) => MembershipPlan.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Locker>> fetchLockers() async {
    final list = await _getList('lockers');
    return list
        .map((item) => Locker.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<dynamic>> _getList(String resource) async {
    try {
      final response = await _client
          .get(Uri.parse('$_baseUrl/$resource'))
          .timeout(_timeout);
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as List<dynamic>;
      }
    } catch (_) {
      // Main server is not reachable — try the mirror below.
    }

    try {
      final response = await _client
          .get(Uri.parse(_mirrorUrl))
          .timeout(_timeout);
      if (response.statusCode != 200) {
        throw ApiException('Server error (${response.statusCode})');
      }
      final db = jsonDecode(response.body) as Map<String, dynamic>;
      return db[resource] as List<dynamic>;
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'No internet connection. Check your network and try again.',
      );
    }
  }
}

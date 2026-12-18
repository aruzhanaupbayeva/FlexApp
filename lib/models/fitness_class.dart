import 'package:flutter/material.dart';

/// One workout class of the club (Yoga, CrossFit, ...), loaded from the REST API.
class FitnessClass {
  final String id;
  final String name;
  final String description;
  final String category;
  final String level;
  final int durationMin;
  final int calories;
  final double price;
  final String trainerId;
  final String trainer;
  final String schedule;

  /// Week days of the class: 1 = Monday ... 7 = Sunday.
  final List<int> days;
  final String time;
  final int spots;
  final String icon;
  final String image;
  final List<String> gains;

  const FitnessClass({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.level,
    required this.durationMin,
    required this.calories,
    required this.price,
    required this.trainerId,
    required this.trainer,
    required this.schedule,
    required this.days,
    required this.time,
    required this.spots,
    required this.icon,
    required this.image,
    required this.gains,
  });

  /// Type-safe parsing. `as num` accepts both 5000 and 5000.0 from JSON,
  /// so the app does not crash when the server sends an int.
  factory FitnessClass.fromJson(Map<String, dynamic> json) {
    return FitnessClass(
      id: json['id'].toString(),
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'Fitness',
      level: json['level'] as String? ?? 'All levels',
      durationMin: (json['durationMin'] as num? ?? 0).toInt(),
      calories: (json['calories'] as num? ?? 0).toInt(),
      price: (json['price'] as num).toDouble(),
      trainerId: (json['trainerId'] ?? '').toString(),
      trainer: json['trainer'] as String? ?? 'Flex Coach',
      schedule: json['schedule'] as String? ?? '',
      days: (json['days'] as List<dynamic>? ?? [])
          .map((d) => (d as num).toInt())
          .toList(),
      time: json['time'] as String? ?? '',
      spots: (json['spots'] as num? ?? 0).toInt(),
      icon: json['icon'] as String? ?? 'fitness',
      image: json['image'] as String? ?? '',
      gains: (json['gains'] as List<dynamic>? ?? [])
          .map((g) => g.toString())
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'category': category,
        'level': level,
        'durationMin': durationMin,
        'calories': calories,
        'price': price,
        'trainerId': trainerId,
        'trainer': trainer,
        'schedule': schedule,
        'days': days,
        'time': time,
        'spots': spots,
        'icon': icon,
        'image': image,
        'gains': gains,
      };

  /// Is there this class on the given date?
  bool isOn(DateTime date) => days.isEmpty || days.contains(date.weekday);

  /// The nearest date (today or later) when this class takes place.
  DateTime nextDate([DateTime? from]) {
    final start = from ?? DateTime.now();
    var date = DateTime(start.year, start.month, start.day);
    for (var i = 0; i < 7; i++) {
      if (isOn(date)) return date;
      date = date.add(const Duration(days: 1));
    }
    return date;
  }

  /// Icon names come from the API as strings, here they become Material icons.
  IconData get iconData {
    switch (icon) {
      case 'yoga':
        return Icons.self_improvement;
      case 'crossfit':
        return Icons.bolt;
      case 'cardio':
        return Icons.directions_run;
      case 'boxing':
        return Icons.sports_mma;
      case 'swim':
        return Icons.pool;
      case 'cycle':
        return Icons.pedal_bike;
      case 'dance':
        return Icons.music_note;
      default:
        return Icons.fitness_center;
    }
  }

  String get priceLabel => formatTenge(price);
}

/// 14990 → "14 990 ₸"
String formatTenge(double value) {
  final digits = value.round().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(digits[i]);
  }
  return '$buffer ₸';
}

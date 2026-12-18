import 'fitness_class.dart';

/// A booked class on a concrete date. Saved on disk with jsonEncode.
class Booking {
  final FitnessClass item;
  final DateTime date;

  const Booking({required this.item, required this.date});

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      item: FitnessClass.fromJson(json['item'] as Map<String, dynamic>),
      date: DateTime.parse(json['date'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'item': item.toJson(),
        'date': date.toIso8601String(),
      };
}


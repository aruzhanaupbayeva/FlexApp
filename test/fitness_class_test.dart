import 'package:flexapp_new/models/fitness_class.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromJson converts int price to double', () {
    final item = FitnessClass.fromJson({
      'id': 1,
      'name': 'Yoga',
      'price': 3000,
    });

    expect(item.id, '1');
    expect(item.price, 3000.0);
    expect(item.price, isA<double>());
  });

  test('toJson and fromJson give the same object', () {
    final item = FitnessClass.fromJson({
      'id': 2,
      'name': 'CrossFit',
      'price': 4500.5,
      'durationMin': 60,
      'icon': 'crossfit',
    });

    final copy = FitnessClass.fromJson(item.toJson());

    expect(copy.name, 'CrossFit');
    expect(copy.price, 4500.5);
    expect(copy.durationMin, 60);
  });
}

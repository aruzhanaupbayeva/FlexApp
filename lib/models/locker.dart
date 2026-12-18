/// A locker in the changing room. The list comes from the REST API.
class Locker {
  final String id;
  final int number;
  final bool isFree;

  const Locker({
    required this.id,
    required this.number,
    required this.isFree,
  });

  factory Locker.fromJson(Map<String, dynamic> json) {
    return Locker(
      id: json['id'].toString(),
      number: (json['number'] as num).toInt(),
      isFree: json['isFree'] as bool? ?? false,
    );
  }
}

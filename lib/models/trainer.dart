/// Club trainer, loaded from the REST API.
class Trainer {
  final String id;
  final String name;
  final String specialty;
  final double rating;
  final int experienceYears;
  final String image;

  const Trainer({
    required this.id,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.experienceYears,
    required this.image,
  });

  factory Trainer.fromJson(Map<String, dynamic> json) {
    return Trainer(
      id: json['id'].toString(),
      name: json['name'] as String,
      specialty: json['specialty'] as String? ?? '',
      rating: (json['rating'] as num? ?? 5).toDouble(),
      experienceYears: (json['experienceYears'] as num? ?? 0).toInt(),
      image: json['image'] as String? ?? '',
    );
  }
}

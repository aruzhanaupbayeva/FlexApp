/// Membership plan (Basic, Premium), loaded from the REST API.
class MembershipPlan {
  final String id;
  final String name;
  final double price;
  final String period;
  final bool isPopular;
  final List<String> features;

  const MembershipPlan({
    required this.id,
    required this.name,
    required this.price,
    required this.period,
    required this.isPopular,
    required this.features,
  });

  factory MembershipPlan.fromJson(Map<String, dynamic> json) {
    return MembershipPlan(
      id: json['id'].toString(),
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      period: json['period'] as String? ?? 'month',
      isPopular: json['isPopular'] as bool? ?? false,
      features: (json['features'] as List<dynamic>? ?? [])
          .map((f) => f.toString())
          .toList(),
    );
  }
}

import 'fitness_class.dart';
import 'membership_plan.dart';

/// What the Payment screen is paying for: a class booking or a membership.
/// Passed between screens with GoRouter `extra`.
class PaymentRequest {
  final FitnessClass? fitnessClass;
  final DateTime? date;
  final MembershipPlan? plan;
  final double total;

  const PaymentRequest.booking({
    required FitnessClass this.fitnessClass,
    required DateTime this.date,
    required this.total,
  }) : plan = null;

  PaymentRequest.membership({required MembershipPlan this.plan})
      : total = plan.price,
        fitnessClass = null,
        date = null;

  bool get isMembership => plan != null;

  String get itemName =>
      isMembership ? '${plan!.name} membership' : fitnessClass!.name;
}

/// Data for the Success screen.
class PaymentResult {
  final PaymentRequest request;
  final String method;

  const PaymentResult({required this.request, required this.method});
}

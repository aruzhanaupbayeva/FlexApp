import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/membership_plan.dart';
import '../models/payment_request.dart';
import '../providers/classes_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/error_view.dart';
import '../widgets/plan_card.dart';

/// "Choose Your Plan": Basic / Premium from the API.
class MembershipScreen extends StatefulWidget {
  const MembershipScreen({super.key});

  @override
  State<MembershipScreen> createState() => _MembershipScreenState();
}

class _MembershipScreenState extends State<MembershipScreen> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClassesProvider>();
    final current = context.watch<UserProvider>().membership;
    final plans = provider.plans;

    MembershipPlan? selected;
    for (final p in plans) {
      if (p.id == _selectedId) selected = p;
    }
    // By default the popular plan is selected.
    if (selected == null && plans.isNotEmpty) {
      selected = plans.firstWhere(
        (p) => p.isPopular,
        orElse: () => plans.first,
      );
    }

    Widget body;
    if (provider.status == LoadStatus.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (provider.status == LoadStatus.error) {
      body = Center(
        child: ErrorView(
          message: provider.error ?? 'Unknown error',
          onRetry: () => context.read<ClassesProvider>().load(),
        ),
      );
    } else {
      body = Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Choose Your Plan',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'Select the membership that fits your goals',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              for (final plan in plans)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: PlanCard(
                    plan: plan,
                    selected: plan.id == selected?.id,
                    isActive: plan.name == current,
                    onTap: () => setState(() => _selectedId = plan.id),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    final isCurrent = selected != null && selected.name == current;

    return Scaffold(
      appBar: AppBar(title: const Text('Membership Plans'), centerTitle: true),
      body: SafeArea(child: body),
      bottomNavigationBar: selected == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: SizedBox(
                  height: 54,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.purple,
                    ),
                    onPressed: isCurrent
                        ? null
                        : () => context.push(
                            '/payment',
                            extra: PaymentRequest.membership(plan: selected!),
                          ),
                    child: Text(
                      isCurrent ? 'This is your plan' : 'Get ${selected.name}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

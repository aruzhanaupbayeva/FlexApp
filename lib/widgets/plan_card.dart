import 'package:flutter/material.dart';

import '../models/fitness_class.dart';
import '../models/membership_plan.dart';
import '../theme/app_theme.dart';

/// Membership plan card. Popular plan is purple, the others are dark.
/// `compact` is used on Home (2 cards in a row), full one on Membership.
class PlanCard extends StatelessWidget {
  final MembershipPlan plan;
  final bool compact;
  final bool selected;
  final bool isActive;
  final VoidCallback? onTap;

  const PlanCard({
    super.key,
    required this.plan,
    this.compact = false,
    this.selected = false,
    this.isActive = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final highlighted = plan.isPopular;
    final textColor = highlighted ? Colors.white : null;
    final secondary = highlighted
        ? Colors.white70
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return Card(
      margin: EdgeInsets.zero,
      color: highlighted ? AppColors.purple : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: selected ? AppColors.purple : Colors.transparent,
          width: 2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(
                    highlighted
                        ? Icons.workspace_premium
                        : Icons.fitness_center,
                    color: highlighted ? Colors.amber : AppColors.purple,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      plan.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  ),
                  if (!compact && plan.isPopular)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Popular',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                  if (!compact && !plan.isPopular)
                    Icon(
                      selected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: AppColors.purple,
                    ),
                ],
              ),
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: formatTenge(plan.price),
                        style: TextStyle(
                          fontSize: compact ? 20 : 26,
                          fontWeight: FontWeight.bold,
                          color: textColor ?? AppColors.purple,
                        ),
                      ),
                      TextSpan(
                        text: ' / ${plan.period}',
                        style: TextStyle(color: secondary),
                      ),
                    ],
                  ),
                ),
              ),
              if (isActive) ...[
                const SizedBox(height: 6),
                Text(
                  '✓ Your current plan',
                  style: TextStyle(
                    color: highlighted ? Colors.white : AppColors.purple,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (!compact) ...[
                const SizedBox(height: 12),
                for (final feature in plan.features)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.check_circle,
                          size: 18,
                          color: highlighted ? Colors.white : AppColors.purple,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            feature,
                            style: TextStyle(color: textColor),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

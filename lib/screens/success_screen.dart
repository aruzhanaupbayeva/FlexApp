import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/fitness_class.dart';
import '../models/payment_request.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';

/// "Booking Successful!" after the demo payment.
class SuccessScreen extends StatelessWidget {
  final PaymentResult result;

  const SuccessScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final request = result.request;
    final isMembership = request.isMembership;
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.elasticOut,
                    builder: (context, value, child) =>
                        Transform.scale(scale: value, child: child),
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: const BoxDecoration(
                        gradient: AppColors.brandGradient,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 64,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    isMembership
                        ? 'Membership Activated!'
                        : 'Booking Successful!',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isMembership
                        ? 'Welcome to ${request.plan!.name}! Enjoy your workouts.'
                        : 'Your spot is reserved. See you at the club!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: secondary),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    margin: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _Row('Item', request.itemName),
                          if (!isMembership) ...[
                            _Row('Date', formatDate(request.date!)),
                            _Row('Time', request.fitnessClass!.time),
                            _Row('Trainer', request.fitnessClass!.trainer),
                          ],
                          _Row('Payment', result.method),
                          const Divider(height: 24),
                          _Row(
                            'Total paid',
                            formatTenge(request.total),
                            bold: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.purple,
                      ),
                      onPressed: () => context.go('/'),
                      child: const Text('Back to Home'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (!isMembership)
                    TextButton(
                      onPressed: () {
                        final router = GoRouter.of(context);
                        router.go('/');
                        router.push('/bookings');
                      },
                      child: const Text('View My Bookings'),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _Row(this.label, this.value, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: bold ? FontWeight.bold : FontWeight.w600,
                fontSize: bold ? 18 : 15,
                color: bold ? AppColors.purple : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

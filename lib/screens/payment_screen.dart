import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/fitness_class.dart';
import '../models/payment_request.dart';
import '../providers/bookings_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';

/// DEMO payment screen: no real money is charged and no card data
/// is entered or saved. "Pay" waits 1.5 s and opens the Success screen.
class PaymentScreen extends StatefulWidget {
  final PaymentRequest request;

  const PaymentScreen({super.key, required this.request});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _Method {
  final String name;
  final String details;
  final IconData icon;

  const _Method(this.name, this.details, this.icon);
}

const _methods = [
  _Method(
    'Kaspi.kz',
    'Pay with Kaspi Gold',
    Icons.account_balance_wallet_outlined,
  ),
  _Method('Bank card', 'Visa •••• 4242', Icons.credit_card),
  _Method('Apple Pay', 'Fast and secure', Icons.phone_iphone),
];

class _PaymentScreenState extends State<PaymentScreen> {
  int _selected = 0;
  bool _isPaying = false;

  Future<void> _pay() async {
    setState(() => _isPaying = true);
    final bookings = context.read<BookingsProvider>();
    final user = context.read<UserProvider>();
    final request = widget.request;

    await Future.delayed(const Duration(milliseconds: 1500));

    if (request.isMembership) {
      await user.setMembership(request.plan!.name);
    } else {
      await bookings.add(request.fitnessClass!, request.date!);
    }
    if (!mounted) return;

    // go() replaces the booking screens, so "back" does not return to payment.
    context.go(
      '/success',
      extra: PaymentResult(request: request, method: _methods[_selected].name),
    );
  }

  @override
  Widget build(BuildContext context) {
    final request = widget.request;
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;

    return Scaffold(
      appBar: AppBar(title: const Text('Payment'), centerTitle: true),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.amber),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text('Demo mode: no real payment is made.'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Select Payment Method',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < _methods.length; i++)
                  Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: i == _selected
                            ? AppColors.purple
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: ListTile(
                      onTap: () => setState(() => _selected = i),
                      leading: Icon(_methods[i].icon, color: AppColors.purple),
                      title: Text(_methods[i].name),
                      subtitle: Text(_methods[i].details),
                      trailing: Icon(
                        i == _selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: AppColors.purple,
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                const Text(
                  'Order Summary',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Card(
                  margin: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.itemName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          request.isMembership
                              ? 'Billed every ${request.plan!.period}'
                              : '${formatDate(request.date!)}, '
                                    '${request.fitnessClass!.time}',
                          style: TextStyle(color: secondary),
                        ),
                        const Divider(height: 24),
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Total Amount',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                            Text(
                              formatTenge(request.total),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.purple,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: SizedBox(
            height: 54,
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.purple),
              onPressed: _isPaying ? null : _pay,
              child: _isPaying
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      'Pay ${formatTenge(request.total)}',
                      style: const TextStyle(fontSize: 16),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

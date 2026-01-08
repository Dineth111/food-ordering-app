import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:food_ordering_app/presentation/theme/app_colors.dart';
import 'package:food_ordering_app/presentation/theme/app_typography.dart';
import 'package:food_ordering_app/presentation/widgets/bottom_nav_bar.dart';
import 'package:food_ordering_app/presentation/providers/cart_provider.dart';

class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({super.key});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  String _selectedPaymentMethod = 'credit_card';
  final _formKey = GlobalKey<FormState>();

  final _cardNumberController = TextEditingController();
  final _cardholderNameController = TextEditingController();
  final _expiryDateController = TextEditingController();
  final _cvvController = TextEditingController();

  @override
  void dispose() {
    _cardNumberController.dispose();
    _cardholderNameController.dispose();
    _expiryDateController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  void _pay() {
    final cartItems = ref.read(cartProvider);
    if (cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your cart is empty.')),
      );
      return;
    }

    if (_selectedPaymentMethod == 'credit_card') {
      final isValid = _formKey.currentState?.validate() ?? false;
      if (!isValid) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter valid card details.')),
        );
        return;
      }
    }

    ref.read(cartProvider.notifier).clearCart();
    GoRouter.of(context).go('/payment-success');
  }

  @override
  Widget build(BuildContext context) {
    final cartItems = ref.watch(cartProvider);
    final totalPrice = ref.watch(cartProvider.notifier).totalPrice;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'For payment:',
                    style: AppTypography.titleLarge,
                  ),
                  Text(
                    '\$${totalPrice.toStringAsFixed(2)}',
                    style: AppTypography.headlineMedium
                        .copyWith(color: AppColors.primary),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Payment Method',
                style: AppTypography.titleMedium,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _selectedPaymentMethod = 'credit_card';
                        });
                      },
                      icon: const Icon(Icons.credit_card),
                      label: const Text('Credit card'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _selectedPaymentMethod == 'credit_card'
                            ? AppColors.primary
                            : AppColors.lightGrey,
                        foregroundColor: _selectedPaymentMethod == 'credit_card'
                            ? AppColors.white
                            : AppColors.textPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _selectedPaymentMethod = 'cash_on_delivery';
                        });
                      },
                      icon: const Icon(Icons.money),
                      label: const Text('Cash on delivery'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            _selectedPaymentMethod == 'cash_on_delivery'
                                ? AppColors.primary
                                : AppColors.lightGrey,
                        foregroundColor:
                            _selectedPaymentMethod == 'cash_on_delivery'
                                ? AppColors.white
                                : AppColors.textPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (_selectedPaymentMethod == 'credit_card') ...[
                const SizedBox(height: 24),
                const Text(
                  'Card Details',
                  style: AppTypography.titleMedium,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _cardNumberController,
                  decoration: const InputDecoration(
                    labelText: 'Card number',
                    hintText: 'Enter card number',
                    prefixIcon: Icon(Icons.credit_card),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    final v = (value ?? '').replaceAll(RegExp(r'\s+'), '');
                    if (v.isEmpty) return 'Card number is required';
                    if (!RegExp(r'^\d{12,19}$').hasMatch(v)) {
                      return 'Enter a valid card number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _cardholderNameController,
                  decoration: const InputDecoration(
                    labelText: 'Cardholder name',
                    hintText: 'Enter cardholder name',
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (value) {
                    final v = (value ?? '').trim();
                    if (v.isEmpty) return 'Cardholder name is required';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _expiryDateController,
                        decoration: const InputDecoration(
                          labelText: 'Expiry date',
                          hintText: 'MM / YYYY',
                        ),
                        keyboardType: TextInputType.datetime,
                        validator: (value) {
                          final v = (value ?? '').trim();
                          if (v.isEmpty) return 'Expiry date is required';
                          final match =
                              RegExp(r'^(0[1-9]|1[0-2])\s*/\s*(\d{4})$')
                                  .firstMatch(v);
                          if (match == null) return 'Use MM / YYYY';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _cvvController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'CVV / CVC',
                          hintText: '***',
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          final v = (value ?? '').trim();
                          if (v.isEmpty) return 'CVV is required';
                          if (!RegExp(r'^\d{3,4}$').hasMatch(v)) {
                            return 'Enter valid CVV';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: cartItems.isEmpty ? null : _pay,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                  ),
                  child: Text('Pay for the order',
                      style: AppTypography.titleMedium
                          .copyWith(color: AppColors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 2),
    );
  }
}

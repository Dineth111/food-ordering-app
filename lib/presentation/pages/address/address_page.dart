import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:food_ordering_app/presentation/theme/app_colors.dart';
import 'package:food_ordering_app/presentation/theme/app_typography.dart';
import 'package:food_ordering_app/presentation/widgets/bottom_nav_bar.dart';

class AddressPage extends StatefulWidget {
  const AddressPage({super.key});

  @override
  State<AddressPage> createState() => _AddressPageState();
}

class _AddressPageState extends State<AddressPage> {
  String? _selectedAddressType;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Address'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Address (House No. Building Street Area)',
                hintText: 'Enter your address',
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Locality / Town',
                hintText: 'Enter your locality or town',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'State',
                hintText: 'Enter your state',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'City/District',
                hintText: 'Enter your city or district',
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Save Address as',
              style: AppTypography.titleMedium,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildAddressTypeButton('Home'),
                _buildAddressTypeButton('Office'),
                _buildAddressTypeButton('Other'),
              ],
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Address saved!')),
                  );
                  GoRouter.of(context).pop(); // Go back to the previous screen
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                ),
                child: Text('Save data',
                    style: AppTypography.titleMedium
                        .copyWith(color: AppColors.white)),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 3),
    );
  }

  Widget _buildAddressTypeButton(String type) {
    final isSelected = _selectedAddressType == type;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: OutlinedButton(
          onPressed: () {
            setState(() {
              _selectedAddressType = type;
            });
          },
          style: OutlinedButton.styleFrom(
            backgroundColor:
                isSelected ? AppColors.primary : Colors.transparent,
            foregroundColor:
                isSelected ? AppColors.white : AppColors.textPrimary,
            side: BorderSide(
                color: isSelected ? AppColors.primary : AppColors.grey),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          child: Text(type,
              style: AppTypography.labelMedium.copyWith(
                  color: isSelected ? AppColors.white : AppColors.textPrimary)),
        ),
      ),
    );
  }
}

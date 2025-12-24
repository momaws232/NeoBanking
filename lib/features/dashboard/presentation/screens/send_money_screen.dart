import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../data/models/transaction_model.dart';
import '../providers/dashboard_provider.dart';

class SendMoneyScreen extends ConsumerStatefulWidget {
  const SendMoneyScreen({super.key});

  @override
  ConsumerState<SendMoneyScreen> createState() => _SendMoneyScreenState();
}

class _SendMoneyScreenState extends ConsumerState<SendMoneyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _recipientController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  SpendingCategory _selectedCategory = SpendingCategory.transfer;

  @override
  void dispose() {
    _recipientController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _handleSend() async {
    if (_formKey.currentState!.validate()) {
      final amount = double.tryParse(_amountController.text) ?? 0.0;
      final success = await ref.read(transactionNotifierProvider.notifier).sendMoney(
            recipientCredential: _recipientController.text.trim(),
            amount: amount,
            category: _selectedCategory,
            description: _descriptionController.text.trim(),
          );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Money sent successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final transactionState = ref.watch(transactionNotifierProvider);
    final isLoading = transactionState.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Send Money'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.darkBackground, Color(0xFF0D0D14)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimensions.screenPaddingH),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Transfer to Anyone',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ).animate().fadeIn().slideX(begin: -0.1),
                  const SizedBox(height: AppDimensions.spacingSm),
                  Text(
                    'Enter email or National ID of the recipient',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ).animate().fadeIn(delay: 100.ms),
                  const SizedBox(height: AppDimensions.spacingXl),

                  // Form Fields
                  _buildRecipientField(),
                  const SizedBox(height: AppDimensions.spacingLg),
                  _buildAmountField(),
                  const SizedBox(height: AppDimensions.spacingLg),
                  _buildCategorySelector(),
                  const SizedBox(height: AppDimensions.spacingLg),
                  _buildDescriptionField(),

                  const SizedBox(height: AppDimensions.spacingXl),

                  if (transactionState.hasError)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
                      child: Text(
                        transactionState.error.toString(),
                        style: const TextStyle(color: AppColors.error),
                      ).animate().shake(),
                    ),

                  GradientButton(
                    onPressed: _handleSend,
                    text: 'Send Money',
                    isLoading: isLoading,
                  ).animate().fadeIn(delay: 400.ms).scale(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecipientField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Recipient', style: TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: AppDimensions.spacingXs),
        TextFormField(
          controller: _recipientController,
          decoration: const InputDecoration(
            hintText: 'Email or 14-digit National ID',
            prefixIcon: Icon(Icons.person_search_rounded),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) return 'Recipient is required';
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildAmountField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Amount', style: TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: AppDimensions.spacingXs),
        TextFormField(
          controller: _amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.primaryGradientStart,
                fontWeight: FontWeight.bold,
              ),
          decoration: const InputDecoration(
            hintText: '0.00',
            suffixText: 'EGP',
            prefixIcon: Icon(Icons.payments_rounded),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) return 'Amount is required';
            final amount = double.tryParse(value);
            if (amount == null || amount <= 0) return 'Enter a valid amount';
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildCategorySelector() {
    final categories = [
      SpendingCategory.transfer,
      SpendingCategory.food,
      SpendingCategory.shopping,
      SpendingCategory.utilities,
      SpendingCategory.entertainment,
      SpendingCategory.other,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Category', style: TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: AppDimensions.spacingSm),
        SizedBox(
          height: 50,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final isSelected = _selectedCategory == category;
              return Padding(
                padding: const EdgeInsets.only(right: AppDimensions.spacingSm),
                child: ChoiceChip(
                  label: Text(category.displayName),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedCategory = category);
                  },
                  backgroundColor: AppColors.darkCard,
                  selectedColor: AppColors.primaryGradientStart.withValues(alpha: 0.2),
                  labelStyle: TextStyle(
                    color: isSelected ? AppColors.primaryGradientStart : AppColors.textTertiary,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Description (Optional)', style: TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: AppDimensions.spacingXs),
        TextFormField(
          controller: _descriptionController,
          decoration: const InputDecoration(
            hintText: 'What is this for?',
            prefixIcon: Icon(Icons.description_rounded),
          ),
          maxLines: 2,
        ),
      ],
    );
  }
}

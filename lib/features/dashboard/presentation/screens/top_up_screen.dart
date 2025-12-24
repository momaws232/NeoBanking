import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/credit_card_widget.dart';

class TopUpScreen extends ConsumerStatefulWidget {
  const TopUpScreen({super.key});

  @override
  ConsumerState<TopUpScreen> createState() => _TopUpScreenState();
}

class _TopUpScreenState extends ConsumerState<TopUpScreen> {
  final _amountController = TextEditingController();
  int _selectedCardIndex = 0;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _handleTopUp(String? cardId) async {
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
      return;
    }

    if (cardId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select or add a card')),
      );
      return;
    }

    final success = await ref.read(transactionNotifierProvider.notifier).topUp(
          amount: amount,
          cardId: cardId,
        );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Balance topped up successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userCardsAsync = ref.watch(userCardsProvider);
    final transactionState = ref.watch(transactionNotifierProvider);
    final isLoading = transactionState.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Top Up Balance'),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add Money',
                  style: Theme.of(context).textTheme.headlineMedium,
                ).animate().fadeIn().slideX(begin: -0.1),
                const SizedBox(height: AppDimensions.spacingSm),
                Text(
                  'Select a card and enter the amount you want to add.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ).animate().fadeIn(delay: 100.ms),
                const SizedBox(height: AppDimensions.spacingXl),

                // Card Selection
                const Text('Select Card', style: TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: AppDimensions.spacingMd),
                userCardsAsync.when(
                  data: (cards) {
                    if (cards.isEmpty) {
                      return _buildEmptyCardState();
                    }
                    return SizedBox(
                      height: 200,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: cards.length,
                        itemBuilder: (context, index) {
                          final card = cards[index];
                          final isSelected = _selectedCardIndex == index;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedCardIndex = index),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                              width: 300,
                              margin: const EdgeInsets.only(right: AppDimensions.spacingMd),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
                                border: Border.all(
                                  color: isSelected ? AppColors.primaryGradientStart : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Opacity(
                                opacity: isSelected ? 1.0 : 0.6,
                                child: CreditCardWidget(
                                  cardNumber: '****${card.lastFourDigits}',
                                  cardholderName: card.cardholderName,
                                  expiryDate: card.expiryDate,
                                  cardType: card.cardType,
                                  gradientColors: isSelected 
                                    ? AppColors.primaryGradient.colors 
                                    : [AppColors.darkCard, AppColors.darkSurface],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, __) => const Text('Error loading cards'),
                ),

                const SizedBox(height: AppDimensions.spacingXl),

                // Amount Input
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Amount', style: TextStyle(color: AppColors.textSecondary)),
                    const SizedBox(height: AppDimensions.spacingXs),
                    TextField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                      decoration: const InputDecoration(
                        hintText: '0.00',
                        suffixText: 'EGP',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppDimensions.spacingXl),

                if (transactionState.hasError)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
                    child: Text(
                      transactionState.error.toString(),
                      style: const TextStyle(color: AppColors.error),
                    ).animate().shake(),
                  ),

                userCardsAsync.when(
                  data: (cards) => GradientButton(
                    onPressed: () => _handleTopUp(cards.isNotEmpty ? cards[_selectedCardIndex].cardId : null),
                    text: 'Top Up Now',
                    isLoading: isLoading,
                  ).animate().fadeIn(delay: 300.ms).scale(),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyCardState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      decoration: BoxDecoration(
        color: AppColors.glassBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        children: [
          const Icon(Icons.credit_card_off_rounded, size: 48, color: AppColors.textTertiary),
          const SizedBox(height: AppDimensions.spacingMd),
          const Text('No cards found. Add a card in settings first.'),
          const SizedBox(height: AppDimensions.spacingMd),
          TextButton.icon(
            onPressed: () {
                // Navigate to cards tab or add card
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Card'),
          ),
        ],
      ),
    ).animate().fadeIn();
  }
}

import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';

/// Apple Wallet-style credit card widget with 3D perspective
class CreditCardWidget extends StatefulWidget {
  final String cardNumber;
  final String cardholderName;
  final String expiryDate;
  final String cardType;
  final List<Color> gradientColors;
  final bool isSelected;
  final VoidCallback? onTap;

  const CreditCardWidget({
    super.key,
    required this.cardNumber,
    required this.cardholderName,
    required this.expiryDate,
    this.cardType = 'visa',
    this.gradientColors = const [Color(0xFF1E3A5F), Color(0xFF0F1C2E)],
    this.isSelected = false,
    this.onTap,
  });

  @override
  State<CreditCardWidget> createState() => _CreditCardWidgetState();
}

class _CreditCardWidgetState extends State<CreditCardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _maskedCardNumber {
    final last4 = widget.cardNumber.length >= 4
        ? widget.cardNumber.substring(widget.cardNumber.length - 4)
        : widget.cardNumber;
    return '•••• •••• •••• $last4';
  }

  Widget get _cardLogo {
    switch (widget.cardType.toLowerCase()) {
      case 'mastercard':
        return _buildMastercardLogo();
      case 'meeza':
        return _buildMeezaLogo();
      case 'visa':
      default:
        return _buildVisaLogo();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _isPressed = true);
        _controller.forward();
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        _controller.reverse();
        widget.onTap?.call();
      },
      onTapCancel: () {
        setState(() => _isPressed = false);
        _controller.reverse();
      },
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: AppDimensions.cardHeight,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: widget.gradientColors,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.gradientColors.first.withValues(alpha: 0.4),
                blurRadius: widget.isSelected ? 30 : 20,
                spreadRadius: widget.isSelected ? 2 : 0,
                offset: const Offset(0, 15),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
            child: Stack(
              children: [
                // Decorative circles
                Positioned(
                  top: -50,
                  right: -50,
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -80,
                  left: -40,
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.03),
                    ),
                  ),
                ),

                // Card Content
                Padding(
                  padding: const EdgeInsets.all(AppDimensions.spacingLg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Chip & Logo
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildChip(),
                          _cardLogo,
                        ],
                      ),

                      const Spacer(),

                      // Card Number
                      Text(
                        _maskedCardNumber,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 3,
                        ),
                      ),

                      const SizedBox(height: AppDimensions.spacingMd),

                      // Footer: Name & Expiry
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'CARD HOLDER',
                                style: TextStyle(
                                  color:
                                      AppColors.textPrimary.withValues(alpha: 0.6),
                                  fontSize: 10,
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.cardholderName.toUpperCase(),
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'EXPIRES',
                                style: TextStyle(
                                  color:
                                      AppColors.textPrimary.withValues(alpha: 0.6),
                                  fontSize: 10,
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.expiryDate,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChip() {
    return Container(
      width: 45,
      height: 35,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFD4AF37),
            Color(0xFFF4E5B2),
            Color(0xFFD4AF37),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Chip lines
          Positioned(
            left: 8,
            top: 8,
            child: Container(
              width: 29,
              height: 4,
              color: Colors.black12,
            ),
          ),
          Positioned(
            left: 8,
            top: 15,
            child: Container(
              width: 29,
              height: 4,
              color: Colors.black12,
            ),
          ),
          Positioned(
            left: 8,
            top: 22,
            child: Container(
              width: 29,
              height: 4,
              color: Colors.black12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisaLogo() {
    return const Text(
      'VISA',
      style: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        fontStyle: FontStyle.italic,
      ),
    );
  }

  Widget _buildMastercardLogo() {
    return SizedBox(
      width: 50,
      height: 30,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            child: Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFEB001B),
              ),
            ),
          ),
          Positioned(
            left: 18,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFF79E1B).withValues(alpha: 0.9),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeezaLogo() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF00A859),
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text(
        'ميزة',
        style: TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Stacked card wallet view (Apple Wallet style)
class CardWalletStack extends StatelessWidget {
  final List<CreditCardWidget> cards;
  final int selectedIndex;
  final Function(int)? onCardTap;

  const CardWalletStack({
    super.key,
    required this.cards,
    this.selectedIndex = 0,
    this.onCardTap,
  });

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) {
      return _buildEmptyState(context);
    }

    return SizedBox(
      height: AppDimensions.cardHeight + (cards.length - 1) * AppDimensions.cardStackOffset,
      child: Stack(
        children: List.generate(cards.length, (index) {
          final isSelected = index == selectedIndex;
          final offset = index * AppDimensions.cardStackOffset;
          final scale = isSelected ? 1.0 : 0.95 - (0.02 * (cards.length - 1 - index));

          return AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            top: offset,
            left: 0,
            right: 0,
            child: AnimatedScale(
              duration: const Duration(milliseconds: 300),
              scale: scale,
              child: GestureDetector(
                onTap: () => onCardTap?.call(index),
                child: cards[index],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      height: AppDimensions.cardHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
        border: Border.all(
          color: AppColors.glassBorder,
          width: 2,
        ),
        color: AppColors.glassBackground,
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_card_rounded,
              size: 48,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            Text(
              'Add your first card',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

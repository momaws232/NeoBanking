import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/widgets/glassmorphic_card.dart';
import '../providers/dashboard_provider.dart';

class ReceiveMoneyScreen extends ConsumerWidget {
  const ReceiveMoneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfileAsync = ref.watch(dashboardUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Receive Money'),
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
          child: userProfileAsync.when(
            data: (profile) {
              if (profile == null) return const Center(child: Text('User not found'));
              
              return SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimensions.screenPaddingH),
                child: Column(
                  children: [
                    const SizedBox(height: AppDimensions.spacingLg),
                    Text(
                      'Your Payment ID',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ).animate().fadeIn(),
                    const SizedBox(height: AppDimensions.spacingXs),
                    Text(
                      profile.fullName ?? 'User',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                      textAlign: TextAlign.center,
                    ).animate().fadeIn(delay: 200.ms),
                    const SizedBox(height: AppDimensions.spacingXl),

                    // QR Code Simulation
                    _buildQRCode(profile.email),
                    
                    const SizedBox(height: AppDimensions.spacingXl),

                    // ID Cards
                    _buildIDCard(
                      context,
                      'Email Address',
                      profile.email,
                      Icons.email_rounded,
                    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.1),
                    
                    const SizedBox(height: AppDimensions.spacingMd),
                    
                    if (profile.nationalId != null)
                      _buildIDCard(
                        context,
                        'National ID',
                        profile.nationalId!,
                        Icons.badge_rounded,
                      ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.1),

                    const SizedBox(height: AppDimensions.spacingXl * 2),
                    
                    Text(
                      'Ask the sender to scan this QR code or use your email/ID to transfer money instantly.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textTertiary,
                          ),
                      textAlign: TextAlign.center,
                    ).animate().fadeIn(delay: 1000.ms),
                  ],
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),
        ),
      ),
    );
  }

  Widget _buildQRCode(String data) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGradientStart.withValues(alpha: 0.3),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        children: [
          // Using a placeholder for QR code image
          Image.network(
            'https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=$data',
            width: 200,
            height: 200,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return const SizedBox(
                width: 200,
                height: 200,
                child: Center(child: CircularProgressIndicator()),
              );
            },
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          const Text(
            'SCAN ME',
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms).scale(duration: 500.ms, curve: Curves.elasticOut);
  }

  Widget _buildIDCard(BuildContext context, String label, String value, IconData icon) {
    return GlassmorphicCard(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppDimensions.spacingSm),
            decoration: BoxDecoration(
              color: AppColors.primaryGradientStart.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            ),
            child: Icon(icon, color: AppColors.primaryGradientStart),
          ),
          const SizedBox(width: AppDimensions.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 12,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              // Copy to clipboard
            },
            icon: const Icon(Icons.copy_rounded, size: 20, color: AppColors.textTertiary),
          ),
        ],
      ),
    );
  }
}

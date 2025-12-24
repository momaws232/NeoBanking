import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../providers/auth_provider.dart';
import '../../../dashboard/presentation/screens/dashboard_screen.dart';

/// KYC Verification Screen with stunning 5-second simulation
class KYCVerificationScreen extends ConsumerStatefulWidget {
  const KYCVerificationScreen({super.key});

  @override
  ConsumerState<KYCVerificationScreen> createState() =>
      _KYCVerificationScreenState();
}

class _KYCVerificationScreenState extends ConsumerState<KYCVerificationScreen>
    with TickerProviderStateMixin {
  late AnimationController _progressController;
  late AnimationController _pulseController;
  late AnimationController _rotationController;
  Timer? _stepTimer;
  int _currentStep = 0;
  bool _isComplete = false;

  final List<String> _verificationSteps = [
    AppStrings.connectingCivilRegistry,
    AppStrings.validatingInfo,
    AppStrings.securingAccount,
    AppStrings.almostDone,
  ];

  @override
  void initState() {
    super.initState();

    // Progress animation (5 seconds total)
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );

    // Pulse animation for the main circle
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    // Rotation for decorative elements
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _startVerification();
  }

  void _startVerification() {
    _progressController.forward();

    // Update step every 1.25 seconds (5 seconds / 4 steps)
    _stepTimer = Timer.periodic(const Duration(milliseconds: 1250), (timer) {
      if (_currentStep < _verificationSteps.length - 1) {
        setState(() => _currentStep++);
      }
    });

    // Complete after 5 seconds
    Future.delayed(const Duration(seconds: 5), () {
      _completeVerification();
    });
  }

  Future<void> _completeVerification() async {
    // Call the completeKyc method which gets user internally
    await ref.read(authNotifierProvider.notifier).completeKyc();

    setState(() => _isComplete = true);

    // Navigate to dashboard after a short delay
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const DashboardScreen(),
            transitionDuration: const Duration(milliseconds: 800),
            transitionsBuilder: (_, animation, __, child) {
              return FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.95, end: 1.0).animate(
                    CurvedAnimation(parent: animation, curve: Curves.easeOut),
                  ),
                  child: child,
                ),
              );
            },
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _progressController.dispose();
    _pulseController.dispose();
    _rotationController.dispose();
    _stepTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.5,
            colors: [
              Color(0xFF1A1A2E),
              AppColors.darkBackground,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              // Main Verification Circle
              _buildVerificationCircle(),

              const SizedBox(height: AppDimensions.spacing3xl),

              // Status Text
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.3),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: Text(
                  _isComplete
                      ? AppStrings.verificationComplete
                      : AppStrings.verifying,
                  key: ValueKey(_isComplete),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: _isComplete
                            ? AppColors.success
                            : AppColors.textPrimary,
                      ),
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: AppDimensions.spacingMd),

              // Step Description
              if (!_isComplete)
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Text(
                    _verificationSteps[_currentStep],
                    key: ValueKey(_currentStep),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ),

              if (_isComplete)
                Text(
                  AppStrings.welcomeToNeoBank,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2),

              const SizedBox(height: AppDimensions.spacingXxl),

              // Progress Bar
              if (!_isComplete) _buildProgressBar(),

              const Spacer(),

              // Security Note
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spacingXxl,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.shield_outlined,
                      color: AppColors.textTertiary,
                      size: 16,
                    ),
                    const SizedBox(width: AppDimensions.spacingXs),
                    Text(
                      'Your data is encrypted and secure',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 500.ms),

              const SizedBox(height: AppDimensions.spacingXl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVerificationCircle() {
    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer rotating ring
          AnimatedBuilder(
            animation: _rotationController,
            builder: (context, child) {
              return Transform.rotate(
                angle: _rotationController.value * 2 * math.pi,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      width: 2,
                      color: AppColors.glassBorder,
                    ),
                  ),
                  child: CustomPaint(
                    painter: _DashedCirclePainter(
                      color: AppColors.primaryGradientStart,
                    ),
                  ),
                ),
              );
            },
          ),

          // Pulsing middle ring
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Transform.scale(
                scale: 0.9 + (_pulseController.value * 0.1),
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      width: 3,
                      color: AppColors.primaryGradientStart.withValues(
                          alpha: 0.3 + (_pulseController.value * 0.3)),
                    ),
                  ),
                ),
              );
            },
          ),

          // Inner gradient circle with icon
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: _isComplete
                  ? AppColors.successGradient
                  : AppColors.primaryGradient,
              boxShadow: [
                BoxShadow(
                  color: (_isComplete
                          ? AppColors.success
                          : AppColors.primaryGradientStart)
                      .withValues(alpha: 0.4),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (child, animation) {
                return ScaleTransition(scale: animation, child: child);
              },
              child: Icon(
                _isComplete ? Icons.check_rounded : Icons.fingerprint_rounded,
                key: ValueKey(_isComplete),
                size: 56,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    ).animate().scale(
          begin: const Offset(0.8, 0.8),
          curve: Curves.elasticOut,
          duration: 800.ms,
        );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spacingXxl),
      child: Column(
        children: [
          // Progress percentage
          AnimatedBuilder(
            animation: _progressController,
            builder: (context, child) {
              return Text(
                '${(_progressController.value * 100).toInt()}%',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.primaryGradientStart,
                    ),
              );
            },
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
            child: AnimatedBuilder(
              animation: _progressController,
              builder: (context, child) {
                return LinearProgressIndicator(
                  value: _progressController.value,
                  minHeight: 6,
                  backgroundColor: AppColors.glassBackground,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.primaryGradientStart,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2);
  }
}

/// Custom painter for dashed circle decoration
class _DashedCirclePainter extends CustomPainter {
  final Color color;

  _DashedCirclePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    const dashCount = 8;
    const sweepAngle = (2 * math.pi / dashCount) * 0.6;

    for (int i = 0; i < dashCount; i++) {
      final startAngle = (2 * math.pi / dashCount) * i;
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(size.width / 2, size.height / 2),
          width: size.width - 10,
          height: size.height - 10,
        ),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

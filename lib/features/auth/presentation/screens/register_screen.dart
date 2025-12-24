import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/glassmorphic_card.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../providers/auth_provider.dart';
import 'kyc_verification_screen.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _nationalIdController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _nationalIdController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(authNotifierProvider.notifier).signUp(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          fullName: _fullNameController.text.trim(),
          nationalId: _nationalIdController.text.trim(),
        );

    if (!mounted) return;

    if (success) {
      // Navigate to KYC verification screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const KYCVerificationScreen(),
        ),
      );
    } else {
      final errorMessage = ref.read(authNotifierProvider.notifier).errorMessage;
      if (errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.darkBackground,
              Color(0xFF0D0D14),
              AppColors.darkBackground,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.screenPaddingH,
            ),
            child: Column(
              children: [
                const SizedBox(height: AppDimensions.spacingLg),

                // Back Button & Title
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Container(
                        padding: const EdgeInsets.all(AppDimensions.spacingXs),
                        decoration: BoxDecoration(
                          color: AppColors.glassBackground,
                          borderRadius: BorderRadius.circular(
                              AppDimensions.radiusSm),
                          border: Border.all(color: AppColors.glassBorder),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: AppColors.textPrimary,
                          size: 18,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      AppStrings.createAccount,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const Spacer(),
                    const SizedBox(width: 48),
                  ],
                ).animate().fadeIn().slideY(begin: -0.1),

                const SizedBox(height: AppDimensions.spacingLg),

                // Registration Form
                GlassmorphicCard(
                  padding: const EdgeInsets.all(AppDimensions.spacingLg),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.joinTheRevolution,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ).animate().fadeIn(delay: 100.ms),

                        const SizedBox(height: AppDimensions.spacingLg),

                        // Full Name
                        _buildTextField(
                          controller: _fullNameController,
                          hintText: AppStrings.fullName,
                          prefixIcon: Icons.badge_outlined,
                          textCapitalization: TextCapitalization.words,
                          validator: Validators.validateFullName,
                        ).animate().fadeIn(delay: 200.ms).slideX(begin: 0.05),

                        const SizedBox(height: AppDimensions.spacingMd),

                        // Email
                        _buildTextField(
                          controller: _emailController,
                          hintText: AppStrings.email,
                          prefixIcon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          validator: Validators.validateEmail,
                        ).animate().fadeIn(delay: 300.ms).slideX(begin: 0.05),

                        const SizedBox(height: AppDimensions.spacingMd),

                        // National ID
                        _buildTextField(
                          controller: _nationalIdController,
                          hintText: AppStrings.nationalId,
                          prefixIcon: Icons.credit_card_outlined,
                          keyboardType: TextInputType.number,
                          maxLength: 14,
                          validator: Validators.validateNationalId,
                        ).animate().fadeIn(delay: 400.ms).slideX(begin: 0.05),

                        const SizedBox(height: AppDimensions.spacingMd),

                        // Password
                        _buildTextField(
                          controller: _passwordController,
                          hintText: AppStrings.password,
                          prefixIcon: Icons.lock_outline_rounded,
                          obscureText: _obscurePassword,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: AppColors.textTertiary,
                            ),
                            onPressed: () {
                              setState(
                                  () => _obscurePassword = !_obscurePassword);
                            },
                          ),
                          validator: Validators.validatePassword,
                        ).animate().fadeIn(delay: 500.ms).slideX(begin: 0.05),

                        const SizedBox(height: AppDimensions.spacingMd),

                        // Confirm Password
                        _buildTextField(
                          controller: _confirmPasswordController,
                          hintText: AppStrings.confirmPassword,
                          prefixIcon: Icons.lock_outline_rounded,
                          obscureText: _obscureConfirmPassword,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirmPassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: AppColors.textTertiary,
                            ),
                            onPressed: () {
                              setState(() => _obscureConfirmPassword =
                                  !_obscureConfirmPassword);
                            },
                          ),
                          validator: (value) =>
                              Validators.validateConfirmPassword(
                                  value, _passwordController.text),
                        ).animate().fadeIn(delay: 600.ms).slideX(begin: 0.05),

                        const SizedBox(height: AppDimensions.spacingXl),

                        // Register Button
                        GradientButton(
                          text: AppStrings.signUp,
                          isLoading: isLoading,
                          onPressed: isLoading ? null : _handleRegister,
                        ).animate().fadeIn(delay: 700.ms).scale(
                            begin: const Offset(0.95, 0.95)),

                        const SizedBox(height: AppDimensions.spacingMd),

                        // Sign In Link
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              AppStrings.haveAccount,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text(
                                AppStrings.signIn,
                                style: TextStyle(
                                  color: AppColors.primaryGradientStart,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ).animate().fadeIn(delay: 800.ms),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: AppDimensions.spacingXl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData prefixIcon,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    bool obscureText = false,
    Widget? suffixIcon,
    int? maxLength,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      obscureText: obscureText,
      maxLength: maxLength,
      validator: validator,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: Icon(prefixIcon, color: AppColors.textTertiary),
        suffixIcon: suffixIcon,
        counterText: '',
      ),
    );
  }
}

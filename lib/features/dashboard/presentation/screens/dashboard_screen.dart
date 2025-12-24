import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../shared/providers/supabase_providers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../analytics/presentation/widgets/spending_chart.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/balance_card.dart';
import '../widgets/credit_card_widget.dart';
import '../widgets/transaction_tile.dart';
import 'send_money_screen.dart';
import 'receive_money_screen.dart';
import 'top_up_screen.dart';
import 'add_expense_screen.dart';
import 'all_transactions_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../../profile/presentation/screens/edit_profile_screen.dart';
import '../../../notifications/presentation/screens/notifications_screen.dart';
import '../../../notifications/presentation/providers/notifications_provider.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _selectedCardIndex = 0;
  bool _balanceVisible = true;
  int _currentNavIndex = 0;

  @override
  Widget build(BuildContext context) {
    final userProfile = ref.watch(userProfileProvider);
    final dashboardUser = ref.watch(dashboardUserProvider);
    final userCards = ref.watch(userCardsProvider);
    final userTransactions = ref.watch(userTransactionsProvider);
    final incomeExpenses = ref.watch(incomeExpensesProvider);
    
    // Set system UI overlay style
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.darkBackground,
              Color(0xFF0D0D14),
            ],
          ),
        ),
        child: SafeArea(
          child: _buildBody(userProfile, dashboardUser, userCards, userTransactions, incomeExpenses),
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildBody(
    AsyncValue userProfileAsync,
    AsyncValue dashboardUserAsync,
    AsyncValue userCardsAsync,
    AsyncValue userTransactionsAsync,
    AsyncValue incomeExpensesAsync,
  ) {
    switch (_currentNavIndex) {
      case 0:
        return _buildHomeTab(userProfileAsync, dashboardUserAsync, userCardsAsync, userTransactionsAsync, incomeExpensesAsync);
      case 1:
        return _buildCardsTab(userCardsAsync);
      case 2:
        return _buildAnalyticsTab();
      case 3:
        return _buildProfileTab(userProfileAsync);
      default:
        return _buildHomeTab(userProfileAsync, dashboardUserAsync, userCardsAsync, userTransactionsAsync, incomeExpensesAsync);
    }
  }

  Widget _buildHomeTab(
    AsyncValue userProfileAsync,
    AsyncValue dashboardUserAsync,
    AsyncValue userCardsAsync,
    AsyncValue userTransactionsAsync,
    AsyncValue incomeExpensesAsync,
  ) {
    return RefreshIndicator(
      onRefresh: () async {
        // Invalidate providers to refresh data
        ref.invalidate(dashboardUserProvider);
        ref.invalidate(userCardsProvider);
        ref.invalidate(userTransactionsProvider);
        ref.invalidate(fullTransactionHistoryProvider);
        ref.invalidate(incomeExpensesProvider);
        await Future.delayed(const Duration(milliseconds: 500));
      },
      color: AppColors.primaryGradientStart,
      backgroundColor: AppColors.darkCard,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.screenPaddingH,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppDimensions.spacingMd),

              // Header with greeting
              _buildHeader(userProfileAsync),

              const SizedBox(height: AppDimensions.spacingLg),

              // Balance Card with real data
              dashboardUserAsync.when(
                data: (user) {
                  final balance = user?.balance ?? 0.0;
                  return incomeExpensesAsync.when(
                    data: (incExp) => BalanceCard(
                      balance: balance,
                      income: incExp['income'] ?? 0.0,
                      expenses: incExp['expenses'] ?? 0.0,
                      isVisible: _balanceVisible,
                      onToggleVisibility: () {
                        setState(() => _balanceVisible = !_balanceVisible);
                      },
                    ),
                    loading: () => BalanceCard(
                      balance: balance,
                      isVisible: _balanceVisible,
                      onToggleVisibility: () {
                        setState(() => _balanceVisible = !_balanceVisible);
                      },
                    ),
                    error: (_, __) => BalanceCard(
                      balance: balance,
                      isVisible: _balanceVisible,
                      onToggleVisibility: () {
                        setState(() => _balanceVisible = !_balanceVisible);
                      },
                    ),
                  );
                },
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (_, __) => BalanceCard(
                  balance: 0.0,
                  isVisible: _balanceVisible,
                  onToggleVisibility: () {
                    setState(() => _balanceVisible = !_balanceVisible);
                  },
                ),
              ),

              const SizedBox(height: AppDimensions.spacingXl),

              // Quick Actions
              _buildQuickActions(),

              const SizedBox(height: AppDimensions.spacingXl),

              // My Cards Section
              _buildSectionHeader('My Cards', onViewAll: () {
                setState(() => _currentNavIndex = 1);
              }),
              const SizedBox(height: AppDimensions.spacingMd),
              _buildHorizontalCards(userCardsAsync, userProfileAsync),

              const SizedBox(height: AppDimensions.spacingXl),

              // Recent Transactions - Header is handled inside TransactionListSection
              _buildTransactionsSection(userTransactionsAsync),

              const SizedBox(height: AppDimensions.spacingXl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionsSection(AsyncValue userTransactionsAsync) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        userTransactionsAsync.when(
          data: (transactions) {
            if (transactions.isEmpty) {
              return Column(
                children: [
                   _buildSectionHeader('Recent Transactions', onViewAll: null),
                   const SizedBox(height: AppDimensions.spacingMd),
                   Container(
                    padding: const EdgeInsets.all(AppDimensions.spacingXl),
                    decoration: BoxDecoration(
                      color: AppColors.glassBackground,
                      borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                      border: Border.all(color: AppColors.glassBorder),
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 48,
                            color: AppColors.textTertiary,
                          ),
                          const SizedBox(height: AppDimensions.spacingMd),
                          Text(
                            'No transactions yet',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppDimensions.spacingXs),
                          Text(
                            'Your transactions will appear here',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ).animate().fadeIn(),
                ],
              );
            }
            return TransactionListSection(
              title: 'Recent Transactions',
              transactions: transactions.take(4).toList(),
              onViewAll: () {
                 Navigator.push(context, MaterialPageRoute(builder: (context) => const AllTransactionsScreen()));
              },
            );
          },
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (_, __) => const Text('Error loading transactions'),
        ),
      ],
    );
  }

  Widget _buildCardsTab(AsyncValue userCardsAsync) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.screenPaddingH),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppDimensions.spacingMd),
          Text(
            'My Cards',
            style: Theme.of(context).textTheme.headlineMedium,
          ).animate().fadeIn().slideX(begin: -0.05),
          const SizedBox(height: AppDimensions.spacingLg),
          
          // Card Stack
          Expanded(
            child: userCardsAsync.when(
              data: (cards) {
                if (cards.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.credit_card_off_outlined,
                          size: 80,
                          color: AppColors.textTertiary,
                        ),
                        const SizedBox(height: AppDimensions.spacingLg),
                        Text(
                          'No cards added yet',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spacingXs),
                        Text(
                          'Add your first card to get started',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ).animate().fadeIn();
                }
                
                final cardWidgets = List<CreditCardWidget>.from(cards.map((card) => CreditCardWidget(
                  cardNumber: '****${card.lastFourDigits}',
                  cardholderName: card.cardholderName,
                  expiryDate: card.expiryDate,
                  cardType: card.cardType,
                  gradientColors: card.cardType == 'visa' 
                    ? [const Color(0xFF1E3A5F), const Color(0xFF0F1C2E)]
                    : [const Color(0xFF2D1B4E), const Color(0xFF1A0F2E)],
                )));
                
                return CardWalletStack(
                  cards: cardWidgets,
                  selectedIndex: _selectedCardIndex,
                  onCardTap: (index) {
                    setState(() => _selectedCardIndex = index);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const Center(child: Text('Error loading cards')),
            ),
          ),

          // Add Card Button
          GestureDetector(
            onTap: () {
              _showAddCardDialog();
            },
            child: Container(
              padding: const EdgeInsets.all(AppDimensions.spacingMd),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.glassBorder),
                borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.add_card_rounded,
                    color: AppColors.primaryGradientStart,
                  ),
                  const SizedBox(width: AppDimensions.spacingXs),
                  Text(
                    'Add New Card',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.primaryGradientStart,
                        ),
                  ),
                ],
              ),
            ),
          ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),

          const SizedBox(height: AppDimensions.spacingLg),
        ],
      ),
    );
  }

  void _showAddCardDialog() {
    final cardNumberController = TextEditingController();
    final cardholderController = TextEditingController();
    final expiryController = TextEditingController();
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add New Card', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 20),
            TextField(
              controller: cardNumberController,
              decoration: const InputDecoration(
                labelText: 'Card Number',
                hintText: '4532 XXXX XXXX 1234',
              ),
              keyboardType: TextInputType.number,
              maxLength: 16,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: cardholderController,
              decoration: const InputDecoration(
                labelText: 'Cardholder Name',
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: expiryController,
              decoration: const InputDecoration(
                labelText: 'Expiry Date',
                hintText: 'MM/YY',
              ),
              maxLength: 5,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final service = ref.read(dashboardServiceProvider);
                  final user = ref.read(currentUserProvider);
                  if (user != null) {
                    await service.addCard(
                      userId: user.id,
                      cardNumber: cardNumberController.text,
                      cardholderName: cardholderController.text,
                      expiryDate: expiryController.text,
                    );
                    
                    ref.read(notificationsProvider.notifier).addNotification(
                      title: 'Card Linked',
                      message: 'Your card ending in ${cardNumberController.text.substring(cardNumberController.text.length - 4)} has been linked.',
                    );

                    ref.invalidate(userCardsProvider);
                    Navigator.pop(context);
                  }
                },
                child: const Text('Add Card'),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsTab() {
    final categorySpending = ref.watch(categorySpendingProvider);
    final incomeExpenses = ref.watch(incomeExpensesProvider);
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.screenPaddingH),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppDimensions.spacingMd),
          Text(
            'Analytics',
            style: Theme.of(context).textTheme.headlineMedium,
          ).animate().fadeIn().slideX(begin: -0.05),
          
          const SizedBox(height: AppDimensions.spacingLg),

          // Spending Chart
          categorySpending.when(
            data: (data) {
              if (data.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: AppColors.glassBackground,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                    border: Border.all(color: AppColors.glassBorder),
                  ),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.pie_chart_outline, size: 64, color: AppColors.textTertiary),
                        const SizedBox(height: 16),
                        Text(
                          'No spending data yet',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Make some transactions to see your analytics',
                          style: Theme.of(context).textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ).animate().fadeIn();
              }
              return SpendingChart(categoryData: data)
                  .animate()
                  .fadeIn(delay: 200.ms)
                  .slideY(begin: 0.05);
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => const Text('Error loading spending data'),
          ),

          const SizedBox(height: AppDimensions.spacingLg),

          // Summary Card
          incomeExpenses.when(
            data: (data) => Container(
              padding: const EdgeInsets.all(AppDimensions.spacingLg),
              decoration: BoxDecoration(
                color: AppColors.glassBackground,
                borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                border: Border.all(color: AppColors.glassBorder),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Text('Total Income', style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 8),
                        Text(
                          '+${(data['income'] ?? 0.0).toStringAsFixed(2)} EGP',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(width: 1, height: 50, color: AppColors.glassBorder),
                  Expanded(
                    child: Column(
                      children: [
                        Text('Total Expenses', style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 8),
                        Text(
                          '-${(data['expenses'] ?? 0.0).toStringAsFixed(2)} EGP',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 400.ms),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),

          const SizedBox(height: AppDimensions.spacingXl),
        ],
      ),
    );
  }

  Widget _buildProfileTab(AsyncValue userProfileAsync) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppDimensions.screenPaddingH),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppDimensions.spacingMd),
          Text(
            'Profile',
            style: Theme.of(context).textTheme.headlineMedium,
          ).animate().fadeIn().slideX(begin: -0.05),
          
          const SizedBox(height: AppDimensions.spacingXl),

          // User Avatar
          Center(
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryGradientStart.withOpacity(0.4),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(
                Icons.person,
                size: 48,
                color: AppColors.textPrimary,
              ),
            ).animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.8, 0.8)),
          ),

          const SizedBox(height: AppDimensions.spacingMd),

          Center(
            child: userProfileAsync.when(
              data: (user) => Column(
                children: [
                  Text(
                    user?.fullName ?? 'User',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    user?.email ?? '',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  if (user?.nationalId != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.glassBackground,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.glassBorder),
                      ),
                      child: Text(
                        'ID: ${user!.nationalId}',
                        style: const TextStyle(
                          color: AppColors.textTertiary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              loading: () => const CircularProgressIndicator(),
              error: (_, __) => const Text('Error loading profile'),
            ),
          ).animate().fadeIn(delay: 300.ms),

          const SizedBox(height: AppDimensions.spacingXl),

          // Profile Actions
          _buildProfileMenuItem(
            icon: Icons.person_outline_rounded,
            title: 'Edit Profile',
            subtitle: 'Change your name',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfileScreen()));
            },
          ).animate().fadeIn(delay: 400.ms),

          const SizedBox(height: AppDimensions.spacingMd),

          _buildProfileMenuItem(
            icon: Icons.settings_outlined,
            title: 'App Settings',
            subtitle: 'Theme, notifications',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
            },
          ).animate().fadeIn(delay: 500.ms),
          
          const SizedBox(height: AppDimensions.spacingXl),

          // Logout Button
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: () {
                ref.read(authNotifierProvider.notifier).signOut();
              },
              icon: const Icon(Icons.logout_rounded, size: 20),
              label: const Text('Sign Out'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.error,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ).animate().fadeIn(delay: 600.ms),

          const SizedBox(height: AppDimensions.spacingXl),
        ],
      ),
    );
  }

  Widget _buildProfileMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.glassBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primaryGradientStart.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.textPrimary, size: 20),
        ),
        title: Text(
          title,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        subtitle: Text(
          subtitle,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.textTertiary),
      ),
    );
  }

  Widget _buildHeader(AsyncValue userProfileAsync) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _getGreeting(),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              userProfileAsync.when(
                data: (user) => Text(
                  user?.fullName ?? 'Welcome!',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                loading: () => const SizedBox(
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                error: (_, __) => Text(
                  'Welcome!',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            ],
          ),
        ),
        // Notification Bell & Settings
        Row(
          children: [
            GestureDetector(
              onTap: () {
                 Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationsScreen()));
              },
              child: Stack(
                children: [
                   Container(
                    padding: const EdgeInsets.all(AppDimensions.spacingSm),
                    decoration: BoxDecoration(
                      color: AppColors.glassBackground,
                      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                      border: Border.all(color: AppColors.glassBorder),
                    ),
                    child: const Icon(
                      Icons.notifications_outlined,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (ref.watch(notificationsProvider).any((n) => !n.isRead))
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.accentCyan,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.darkBackground, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
              },
              child: Container(
                padding: const EdgeInsets.all(AppDimensions.spacingSm),
                decoration: BoxDecoration(
                  color: AppColors.glassBackground,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: const Icon(
                  Icons.settings_outlined,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ],
    ).animate().fadeIn().slideY(begin: -0.1);
  }

  Widget _buildQuickActions() {
    final actions = [
      {'icon': Icons.arrow_upward_rounded, 'label': 'Send', 'color': AppColors.primaryGradientStart},
      {'icon': Icons.arrow_downward_rounded, 'label': 'Receive', 'color': AppColors.success},
      {'icon': Icons.account_balance_wallet_rounded, 'label': 'Top Up', 'color': AppColors.accentCyan},
      {'icon': Icons.receipt_long_rounded, 'label': 'Expenses', 'color': AppColors.warning},
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: actions.asMap().entries.map((entry) {
        final action = entry.value;
        final label = action['label'] as String;
        
        return GestureDetector(
          onTap: () {
            switch (label) {
              case 'Send':
                Navigator.push(context, MaterialPageRoute(builder: (context) => const SendMoneyScreen()));
                break;
              case 'Receive':
                Navigator.push(context, MaterialPageRoute(builder: (context) => const ReceiveMoneyScreen()));
                break;
              case 'Top Up':
                Navigator.push(context, MaterialPageRoute(builder: (context) => const TopUpScreen()));
                break;
              case 'Expenses':
                Navigator.push(context, MaterialPageRoute(builder: (context) => const AddExpenseScreen()));
                break;
            }
          },
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: (action['color'] as Color).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                ),
                child: Icon(
                  action['icon'] as IconData,
                  color: action['color'] as Color,
                  size: 24,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingXs),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
        ).animate().fadeIn(delay: (entry.key * 100 + 500).ms).scale(begin: const Offset(0.8, 0.8));
      }).toList(),
    );
  }

  Widget _buildSectionHeader(String title, {VoidCallback? onViewAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        if (onViewAll != null)
          TextButton(
            onPressed: onViewAll,
            child: const Text('View All'),
          ),
      ],
    );
  }

  Widget _buildHorizontalCards(AsyncValue userCardsAsync, AsyncValue userProfileAsync) {
    return SizedBox(
      height: AppDimensions.cardHeight,
      child: userCardsAsync.when(
        data: (cards) {
          if (cards.isEmpty) {
            // Show placeholder for no cards
            return ListView(
              scrollDirection: Axis.horizontal,
              children: [
                Container(
                  width: 300,
                  margin: const EdgeInsets.only(right: AppDimensions.spacingMd),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _showAddCardDialog,
                      borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
                      child: Container(
                        padding: const EdgeInsets.all(AppDimensions.spacingXl),
                        decoration: BoxDecoration(
                          color: AppColors.glassBackground,
                          borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
                          border: Border.all(color: AppColors.glassBorder),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(AppDimensions.spacingMd),
                              decoration: BoxDecoration(
                                color: AppColors.primaryGradientStart.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.add_rounded,
                                color: AppColors.primaryGradientStart,
                                size: 32,
                              ),
                            ),
                            const SizedBox(height: AppDimensions.spacingSm),
                            Text(
                              'Add Your First Card',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ).animate().fadeIn(),
              ],
            );
          }

          final name = userProfileAsync.valueOrNull?.fullName ?? 'Cardholder';
          
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: cards.length + 1,
            itemBuilder: (context, index) {
              if (index == cards.length) {
                // Add Card Button
                return Container(
                  width: 280,
                  margin: const EdgeInsets.only(right: AppDimensions.spacingMd),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _showAddCardDialog,
                      borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.glassBorder, width: 2),
                          borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(AppDimensions.spacingMd),
                                decoration: BoxDecoration(
                                  color: AppColors.glassBackground,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.add_rounded,
                                  color: AppColors.primaryGradientStart,
                                  size: 32,
                                ),
                              ),
                              const SizedBox(height: AppDimensions.spacingSm),
                              Text(
                                'Add Card',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ).animate().fadeIn(delay: (index * 100 + 200).ms);
              }

              final card = cards[index];
              return Container(
                width: 300,
                margin: EdgeInsets.only(
                  right: index < cards.length ? AppDimensions.spacingMd : 0,
                ),
                child: CreditCardWidget(
                  cardNumber: '****${card.lastFourDigits}',
                  cardholderName: card.cardholderName.isNotEmpty ? card.cardholderName : name,
                  expiryDate: card.expiryDate,
                  cardType: card.cardType,
                  gradientColors: card.cardType == 'visa' 
                    ? [const Color(0xFF1E3A5F), const Color(0xFF0F1C2E)]
                    : card.cardType == 'mastercard'
                      ? [const Color(0xFF2D1B4E), const Color(0xFF1A0F2E)]
                      : [const Color(0xFF1E5F3A), const Color(0xFF0F2E1C)],
                ),
              ).animate().fadeIn(delay: (index * 100 + 200).ms).slideX(begin: 0.1);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Error loading cards')),
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        border: Border(
          top: BorderSide(color: AppColors.glassBorder, width: 0.5),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingLg,
            vertical: AppDimensions.spacingXs,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.home_rounded, 'Home'),
              _buildNavItem(1, Icons.credit_card_rounded, 'Cards'),
              _buildNavItem(2, Icons.pie_chart_rounded, 'Analytics'),
              _buildNavItem(3, Icons.person_rounded, 'Profile'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentNavIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentNavIndex = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingMd,
          vertical: AppDimensions.spacingXs,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryGradientStart.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected
                  ? AppColors.primaryGradientStart
                  : AppColors.textTertiary,
              size: 24,
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: AppColors.primaryGradientStart,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning ☀️';
    if (hour < 17) return 'Good Afternoon 🌤️';
    return 'Good Evening 🌙';
  }
}

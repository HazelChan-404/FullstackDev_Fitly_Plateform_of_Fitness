import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/providers/auth_providers.dart';
import 'package:workout_tracker/widgets/common/loading_widget.dart';
import 'package:workout_tracker/widgets/common/error_widget.dart';
import 'package:workout_tracker/widgets/common/primary_button.dart';

/// Authentication screen
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final authNotifier = ref.watch(authNotifierProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: child,
              ),
            );
          },
          child: authState.when(
            data: (user) {
              if (user != null) {
                // User is already authenticated, the app will navigate automatically
                return const LoadingWidget(message: 'Loading...');
              }
              return _buildAuthContent(context, authNotifier);
            },
            loading: () => const LoadingWidget(message: 'Initializing...'),
            error: (error, stack) => ErrorDisplayWidget(
              message: 'Authentication error',
              details: error.toString(),
              onRetry: () => ref.refresh(authStateProvider),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAuthContent(BuildContext context, AuthNotifier authNotifier) {
    final authState = ref.watch(authNotifierProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 60),
          _buildLogo(),
          const SizedBox(height: 40),
          _buildWelcomeText(context),
          const SizedBox(height: 48),
          _buildAuthButtons(context, authNotifier, authState),
          const SizedBox(height: 32),
          _buildFeatures(context),
          const SizedBox(height: 40),
          _buildTermsAndPrivacy(context),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).primaryColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Icon(
        Icons.fitness_center,
        size: 60,
        color: Theme.of(context).colorScheme.onPrimary,
      ),
    );
  }

  Widget _buildWelcomeText(BuildContext context) {
    return Column(
      children: [
        Text(
          'Workout Tracker',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onBackground,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Track your fitness journey',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onBackground.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildAuthButtons(
    BuildContext context,
    AuthNotifier authNotifier,
    AuthState authState,
  ) {
    return Column(
      children: [
        // Google Sign-In Button
        PrimaryButton(
          text: 'Sign in with Google',
          icon: Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.g_mobiledata,
              size: 16,
              color: Color(0xFF4285F4),
            ),
          ),
          onPressed: authState.isLoading ? null : () => _signInWithGoogle(authNotifier),
          isLoading: authState.isLoading,
          isFullWidth: true,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          height: 56,
        ),

        const SizedBox(height: 16),

        // Anonymous Sign-In Button
        SecondaryButton(
          text: 'Try Without Account',
          icon: const Icon(Icons.person_outline),
          onPressed: authState.isLoading ? null : () => _signInAnonymously(authNotifier),
          isLoading: authState.isLoading,
          isFullWidth: true,
          height: 56,
        ),

        // Error display
        if (authState.hasError) ...[
          const SizedBox(height: 16),
          ErrorTextWidget(
            message: authState.error ?? 'An error occurred',
          ),
        ],
      ],
    );
  }

  Widget _buildFeatures(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 24),
        Text(
          'Why Choose Workout Tracker?',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        _buildFeatureItem(
          context,
          Icons.track_changes,
          'Track Progress',
          'Monitor your workouts and see improvement over time',
        ),
        const SizedBox(height: 12),
        _buildFeatureItem(
          context,
          Icons.fitness_center,
          'Exercise Library',
          'Access hundreds of exercises with detailed instructions',
        ),
        const SizedBox(height: 12),
        _buildFeatureItem(
          context,
          Icons.insert_chart,
          'Detailed Analytics',
          'Get insights into your training patterns and performance',
        ),
      ],
    );
  }

  Widget _buildFeatureItem(
    BuildContext context,
    IconData icon,
    String title,
    String description,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 20,
            color: Theme.of(context).primaryColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onBackground.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTermsAndPrivacy(BuildContext context) {
    return Column(
      children: [
        TextButtonWidget(
          text: 'Terms of Service',
          onPressed: () => _showTermsOfService(context),
        ),
        const SizedBox(height: 8),
        TextButtonWidget(
          text: 'Privacy Policy',
          onPressed: () => _showPrivacyPolicy(context),
        ),
        const SizedBox(height: 16),
        Text(
          'By continuing, you agree to our Terms of Service and Privacy Policy',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onBackground.withOpacity(0.6),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  void _signInWithGoogle(AuthNotifier authNotifier) {
    authNotifier.signInWithGoogle();
  }

  void _signInAnonymously(AuthNotifier authNotifier) {
    authNotifier.signInAnonymously();
  }

  void _showTermsOfService(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terms of Service'),
        content: const SingleChildScrollView(
          child: Text(
            'Workout Tracker Terms of Service\n\n'
            '1. Acceptance of Terms\n'
            'By using Workout Tracker, you agree to these terms.\n\n'
            '2. Use of Service\n'
            'You may use our service for lawful purposes only.\n\n'
            '3. Privacy\n'
            'Your privacy is important to us. Please review our Privacy Policy.\n\n'
            '4. Data Storage\n'
            'Workout data is stored securely and used to provide the service.\n\n'
            '5. Limitation of Liability\n'
            'We are not liable for any damages arising from your use of the service.\n\n'
            '6. Changes to Terms\n'
            'We reserve the right to modify these terms at any time.\n\n'
            'Last updated: 2024',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const SingleChildScrollView(
          child: Text(
            'Workout Tracker Privacy Policy\n\n'
            '1. Information We Collect\n'
            'We collect workout data, exercise preferences, and usage analytics.\n\n'
            '2. How We Use Information\n'
            'Your data is used to provide personalized workout experiences and improve our service.\n\n'
            '3. Data Security\n'
            'We implement appropriate security measures to protect your information.\n\n'
            '4. Data Sharing\n'
            'We do not sell your personal information to third parties.\n\n'
            '5. Your Rights\n'
            'You have the right to access, modify, or delete your data.\n\n'
            '6. Contact Us\n'
            'If you have questions about this policy, please contact us.\n\n'
            'Last updated: 2024',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
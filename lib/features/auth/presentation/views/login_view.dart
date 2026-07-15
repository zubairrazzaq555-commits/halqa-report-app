import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../auth_controller.dart';

/// Login screen with two-tab interface:
/// - Circle Login (Circle ID + Access Code)
/// - Nazim/Admin Login (Email + Password)
class LoginView extends ConsumerStatefulWidget {
  const LoginView({super.key});

  @override
  ConsumerState<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends ConsumerState<LoginView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  // Circle form
  final _circleIdController = TextEditingController();
  final _accessCodeController = TextEditingController();
  final _circleFormKey = GlobalKey<FormState>();

  // Nazim/Admin form
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFormKey = GlobalKey<FormState>();

  bool _obscurePassword = true;
  bool _obscureAccessCode = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      // Clear errors when switching tabs
      if (_tabController.indexIsChanging) {
        ref.read(authControllerProvider.notifier).clearError();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _circleIdController.dispose();
    _accessCodeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleCircleLogin() {
    if (!_circleFormKey.currentState!.validate()) return;
    ref.read(authControllerProvider.notifier).signInWithCircle(
          _circleIdController.text,
          _accessCodeController.text,
        );
  }

  void _handleEmailLogin() {
    if (!_emailFormKey.currentState!.validate()) return;
    ref.read(authControllerProvider.notifier).signInWithEmail(
          _emailController.text,
          _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(authControllerProvider);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isWide = screenWidth > 600;

    // Show error snackbar reactively
    ref.listen<AuthState>(authControllerProvider, (prev, next) {
      if (next.errorMessage != null && next.errorMessage != prev?.errorMessage) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(next.errorMessage!),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              margin: EdgeInsets.symmetric(
                horizontal: isWide ? screenWidth * 0.25 : 16,
                vertical: 16,
              ),
            ),
          );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Logo & Title ─────────────────────────────
                  _buildHeader(theme),
                  const SizedBox(height: 36),

                  // ── Login Card ───────────────────────────────
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.outline,
                        width: 0.5,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Tab bar
                        _buildTabBar(theme),

                        // Tab content
                        AnimatedSize(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                          child: SizedBox(
                            // Height adapts to content
                            child: _tabController.index == 0
                                ? _buildCircleForm(theme, authState)
                                : _buildEmailForm(theme, authState),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(
            Icons.assessment_rounded,
            size: 40,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Monthly Reporting',
          style: theme.textTheme.headlineMedium?.copyWith(
            color: AppColors.onBackground,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Sign in to continue',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(10),
      ),
      child: TabBar(
        controller: _tabController,
        onTap: (_) => setState(() {}), // Rebuild to swap forms
        indicator: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.onSurfaceVariant,
        labelStyle: theme.textTheme.labelLarge?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: theme.textTheme.labelLarge?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        splashFactory: NoSplash.splashFactory,
        tabs: const [
          Tab(text: 'Circle Login'),
          Tab(text: 'Nazim / Admin'),
        ],
      ),
    );
  }

  Widget _buildCircleForm(ThemeData theme, AuthState authState) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Form(
        key: _circleFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Circle ID
            Text(
              'Circle ID',
              style: theme.textTheme.labelLarge?.copyWith(
                color: AppColors.onSurface,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _circleIdController,
              textInputAction: TextInputAction.next,
              keyboardType: TextInputType.text,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                hintText: 'e.g. CIR-001',
                prefixIcon: Icon(Icons.tag_rounded, size: 20),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter Circle ID' : null,
              onChanged: (_) => ref.read(authControllerProvider.notifier).clearError(),
            ),
            const SizedBox(height: 16),

            // Access Code
            Text(
              'Access Code',
              style: theme.textTheme.labelLarge?.copyWith(
                color: AppColors.onSurface,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _accessCodeController,
              textInputAction: TextInputAction.done,
              obscureText: _obscureAccessCode,
              decoration: InputDecoration(
                hintText: 'Enter access code',
                prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureAccessCode
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                    color: AppColors.onSurfaceVariant,
                  ),
                  onPressed: () =>
                      setState(() => _obscureAccessCode = !_obscureAccessCode),
                ),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter access code' : null,
              onFieldSubmitted: (_) => _handleCircleLogin(),
              onChanged: (_) => ref.read(authControllerProvider.notifier).clearError(),
            ),
            const SizedBox(height: 24),

            // Submit
            _buildSubmitButton(
              label: 'Sign In as Circle',
              isLoading: authState.isLoading,
              onPressed: _handleCircleLogin,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailForm(ThemeData theme, AuthState authState) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Form(
        key: _emailFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Email
            Text(
              'Email',
              style: theme.textTheme.labelLarge?.copyWith(
                color: AppColors.onSurface,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _emailController,
              textInputAction: TextInputAction.next,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: const InputDecoration(
                hintText: 'you@example.com',
                prefixIcon: Icon(Icons.email_outlined, size: 20),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Enter your email';
                if (!v.contains('@')) return 'Enter a valid email';
                return null;
              },
              onChanged: (_) => ref.read(authControllerProvider.notifier).clearError(),
            ),
            const SizedBox(height: 16),

            // Password
            Text(
              'Password',
              style: theme.textTheme.labelLarge?.copyWith(
                color: AppColors.onSurface,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _passwordController,
              textInputAction: TextInputAction.done,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                hintText: 'Enter password',
                prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                    color: AppColors.onSurfaceVariant,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter your password' : null,
              onFieldSubmitted: (_) => _handleEmailLogin(),
              onChanged: (_) => ref.read(authControllerProvider.notifier).clearError(),
            ),
            const SizedBox(height: 24),

            // Submit
            _buildSubmitButton(
              label: 'Sign In',
              isLoading: authState.isLoading,
              onPressed: _handleEmailLogin,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton({
    required String label,
    required bool isLoading,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: isLoading
            ? const SizedBox(
                key: ValueKey('loading'),
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Text(
                label,
                key: const ValueKey('label'),
              ),
      ),
    );
  }
}

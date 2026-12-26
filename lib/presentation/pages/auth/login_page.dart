import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/form_validators.dart';
import '../../controllers/auth_controller.dart';
import '../../widgets/auth_scaffold.dart';
import 'forgot_password_page.dart';
import 'guest_access_page.dart';
import 'signup_page.dart';

/// Modern Login screen with validation, password toggle, forgot link, and guest entry.
class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    required this.authController,
    required this.onAuthenticated,
  });

  final AuthController authController;
  final VoidCallback onAuthenticated;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _authError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _authError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    final result = await widget.authController.signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result.isSuccess) {
      widget.onAuthenticated();
    } else {
      setState(() => _authError = result.errorMessage);
    }
  }

  void _openSignUp() {
    Navigator.of(context).push<void>(
      buildAuthRoute(
        SignUpPage(
          authController: widget.authController,
          onAuthenticated: widget.onAuthenticated,
        ),
      ),
    );
  }

  void _openForgotPassword() {
    Navigator.of(context).push<void>(
      buildAuthRoute(
        ForgotPasswordPage(
          authController: widget.authController,
          initialEmail: _emailController.text.trim(),
        ),
      ),
    );
  }

  void _openGuestAccess() {
    Navigator.of(context).push<void>(
      buildAuthRoute(
        GuestAccessPage(
          authController: widget.authController,
          onAuthenticated: widget.onAuthenticated,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AuthScaffold(
      badge: 'WELCOME BACK',
      title: 'Log in to Formly',
      subtitle: 'Access your multi-step wizards and saved response history.',
      footer: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            "Don't have an account? ",
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          TextButton(
            onPressed: _openSignUp,
            child: const Text('Sign Up'),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_authError != null) ...[
              AuthMessageBanner(message: _authError!),
              const SizedBox(height: AppSpacing.md),
            ],
            Text('Email Address', style: theme.textTheme.labelLarge),
            const SizedBox(height: AppSpacing.xs),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: FormValidators.validateEmail,
              onChanged: (_) {
                if (_authError != null) setState(() => _authError = null);
              },
              decoration: const InputDecoration(
                hintText: 'you@example.com',
                prefixIcon: Icon(Icons.email_outlined, size: 20),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xs,
              children: [
                Text('Password', style: theme.textTheme.labelLarge),
                TextButton(
                  onPressed: _openForgotPassword,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: 6,
                    ),
                    minimumSize: const Size(48, 44),
                    tapTargetSize: MaterialTapTargetSize.padded,
                  ),
                  child: const Text('Forgot password?'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              validator: FormValidators.validatePassword,
              onFieldSubmitted: (_) => _submit(),
              onChanged: (_) {
                if (_authError != null) setState(() => _authError = null);
              },
              decoration: InputDecoration(
                hintText: 'Enter your password',
                prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                suffixIcon: IconButton(
                  tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                  ),
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton.icon(
              onPressed: _isSubmitting ? null : _submit,
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.login_rounded, size: 18),
              label: Text(_isSubmitting ? 'Signing in...' : 'Sign In'),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                  child: Text(
                    'or',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: _isSubmitting ? null : _openGuestAccess,
              icon: const Icon(Icons.person_outline_rounded, size: 19),
              label: const Text('Continue as Guest'),
            ),
          ],
        ),
      ),
    );
  }
}

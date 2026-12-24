import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/form_validators.dart';
import '../../controllers/auth_controller.dart';
import '../../widgets/auth_scaffold.dart';

/// Modern Forgot Password screen with email validation and confirmation state.
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({
    super.key,
    required this.authController,
    this.initialEmail = '',
  });

  final AuthController authController;
  final String initialEmail;

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;

  bool _isSubmitting = false;
  bool _linkSent = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendReset() async {
    setState(() => _errorMessage = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    final result = await widget.authController.sendPasswordReset(
      _emailController.text,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result.isSuccess) {
      setState(() => _linkSent = true);
    } else {
      setState(() => _errorMessage = result.errorMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AuthScaffold(
      showBackButton: true,
      badge: 'ACCOUNT RECOVERY',
      title: _linkSent ? 'Check your email' : 'Reset password',
      subtitle: _linkSent
          ? 'We prepared reset instructions for your account.'
          : 'Enter your registered email and we will send you a reset link.',
      footer: TextButton.icon(
        onPressed: () => Navigator.of(context).pop(),
        icon: const Icon(Icons.arrow_back_rounded, size: 17),
        label: const Text('Back to Login'),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        child: _linkSent
            ? _ResetSentView(
                key: const ValueKey('reset_sent'),
                email: _emailController.text.trim(),
                onResend: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Reset instructions sent again.'),
                    ),
                  );
                },
                onBackToLogin: () => Navigator.of(context).pop(),
              )
            : Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  key: const ValueKey('reset_form'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_errorMessage != null) ...[
                      AuthMessageBanner(message: _errorMessage!),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    Center(
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.lock_reset_rounded,
                          size: 30,
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text('Email Address', style: theme.textTheme.labelLarge),
                    const SizedBox(height: AppSpacing.xs),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      validator: FormValidators.validateEmail,
                      onFieldSubmitted: (_) => _sendReset(),
                      decoration: const InputDecoration(
                        hintText: 'you@example.com',
                        prefixIcon: Icon(Icons.email_outlined, size: 20),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    FilledButton.icon(
                      onPressed: _isSubmitting ? null : _sendReset,
                      icon: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send_rounded, size: 18),
                      label: Text(
                        _isSubmitting ? 'Sending...' : 'Send Reset Link',
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _ResetSentView extends StatelessWidget {
  const _ResetSentView({
    super.key,
    required this.email,
    required this.onResend,
    required this.onBackToLogin,
  });

  final String email;
  final VoidCallback onResend;
  final VoidCallback onBackToLogin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.mark_email_read_outlined,
              size: 30,
              color: AppColors.success,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AuthMessageBanner(
          message: 'A password reset link was prepared for $email.',
          isError: false,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Note: Formly runs offline-first in demo mode, so no external email is dispatched.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        FilledButton(
          onPressed: onBackToLogin,
          child: const Text('Return to Login'),
        ),
        const SizedBox(height: AppSpacing.xs),
        OutlinedButton.icon(
          onPressed: onResend,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: const Text('Resend Link'),
        ),
      ],
    );
  }
}

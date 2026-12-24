import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../controllers/auth_controller.dart';
import '../../widgets/auth_scaffold.dart';
import 'signup_page.dart';

/// Dedicated Guest Access screen letting users start immediately with no account.
class GuestAccessPage extends StatefulWidget {
  const GuestAccessPage({
    super.key,
    required this.authController,
    required this.onAuthenticated,
  });

  final AuthController authController;
  final VoidCallback onAuthenticated;

  @override
  State<GuestAccessPage> createState() => _GuestAccessPageState();
}

class _GuestAccessPageState extends State<GuestAccessPage> {
  final _nameController = TextEditingController();
  bool _isEntering = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _enterAsGuest() async {
    setState(() => _isEntering = true);
    await widget.authController.continueAsGuest(
      displayName: _nameController.text,
    );
    if (!mounted) return;
    setState(() => _isEntering = false);
    widget.onAuthenticated();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AuthScaffold(
      showBackButton: true,
      badge: 'GUEST ACCESS',
      title: 'Explore without signing up',
      subtitle:
          'Jump right into Formly now. You can always create an account later from Settings.',
      footer: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Want a personal profile? ',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pushReplacement<void, void>(
                buildAuthRoute(
                  SignUpPage(
                    authController: widget.authController,
                    onAuthenticated: widget.onAuthenticated,
                  ),
                ),
              );
            },
            child: const Text('Create Account'),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(
                color: colorScheme.outlineVariant,
              ),
            ),
            child: const Column(
              children: [
                _GuestPerkRow(
                  icon: Icons.layers_outlined,
                  text: 'Access all 3 multi-step form wizards immediately',
                ),
                SizedBox(height: AppSpacing.sm),
                _GuestPerkRow(
                  icon: Icons.verified_outlined,
                  text: 'Full inline validation and review before submitting',
                ),
                SizedBox(height: AppSpacing.sm),
                _GuestPerkRow(
                  icon: Icons.offline_bolt_outlined,
                  text: 'Saved offline locally on this device',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Display Name (optional)',
            style: theme.textTheme.labelLarge,
          ),
          const SizedBox(height: AppSpacing.xs),
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _enterAsGuest(),
            decoration: const InputDecoration(
              hintText: 'Guest',
              prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          FilledButton.icon(
            onPressed: _isEntering ? null : _enterAsGuest,
            icon: _isEntering
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.arrow_forward_rounded, size: 18),
            label: Text(_isEntering ? 'Opening Formly...' : 'Enter as Guest'),
          ),
        ],
      ),
    );
  }
}

class _GuestPerkRow extends StatelessWidget {
  const _GuestPerkRow({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Row(
      children: [
        Icon(
          icon,
          size: 19,
          color: isDark ? AppColors.navyBright : AppColors.navyPrimary,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

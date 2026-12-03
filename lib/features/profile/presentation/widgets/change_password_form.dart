import 'package:flutter/material.dart';

import 'package:daymark_tracking/core/present/widgets/glass_card.dart';
import 'package:daymark_tracking/core/present/widgets/glass_text_field.dart';
import 'package:daymark_tracking/core/present/widgets/global_snackbar.dart';
import 'package:daymark_tracking/core/present/widgets/gradient_submit_button.dart';
import 'package:daymark_tracking/core/theme/app_theme.dart';

class ChangePasswordForm extends StatefulWidget {
  const ChangePasswordForm({super.key});

  @override
  State<ChangePasswordForm> createState() => _ChangePasswordFormState();
}

class _ChangePasswordFormState extends State<ChangePasswordForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _currentController = TextEditingController();
  final TextEditingController _newController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _hasMinLength = false;

  @override
  void initState() {
    super.initState();
    _newController.addListener(_onPasswordChanged);
  }

  void _onPasswordChanged() {
    final bool valid = _newController.text.length >= 8;
    if (valid != _hasMinLength) {
      setState(() => _hasMinLength = valid);
    }
  }

  @override
  void dispose() {
    _newController.removeListener(_onPasswordChanged);
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    GlobalSnackbar.showInfo(
      'Change password backend endpoint is not enabled yet.',
      context: context,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Center(
          child: Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: AppTheme.primaryButtonGradient,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppTheme.accentBlue.withValues(alpha: 0.35),
                  blurRadius: 20,
                ),
              ],
            ),
            child: const Icon(
              Icons.lock_outline_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Update your password',
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontSize: 22),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        const Text('Keep your account secure', textAlign: TextAlign.center),
        const SizedBox(height: 20),
        GlassCard(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                GlassTextField(
                  controller: _currentController,
                  hintText: 'Current Password',
                  prefixIcon: Icons.lock_outline_rounded,
                  obscureText: _obscureCurrent,
                  validator: (String? v) =>
                      (v ?? '').isEmpty ? 'Current password required' : null,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureCurrent
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: () =>
                        setState(() => _obscureCurrent = !_obscureCurrent),
                  ),
                ),
                const SizedBox(height: 14),
                GlassTextField(
                  controller: _newController,
                  hintText: 'New Password',
                  prefixIcon: Icons.lock_outline_rounded,
                  obscureText: _obscureNew,
                  validator: (String? v) => (v ?? '').length < 8
                      ? 'Password must be at least 8 characters'
                      : null,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureNew
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: () => setState(() => _obscureNew = !_obscureNew),
                  ),
                ),
                const SizedBox(height: 14),
                GlassTextField(
                  controller: _confirmController,
                  hintText: 'Confirm New Password',
                  prefixIcon: Icons.lock_outline_rounded,
                  obscureText: _obscureConfirm,
                  textInputAction: TextInputAction.done,
                  validator: (String? v) => (v ?? '') != _newController.text
                      ? 'Passwords do not match'
                      : null,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirm
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        GlassCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              Icon(
                _hasMinLength
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 18,
                color: _hasMinLength
                    ? AppTheme.successColor
                    : Theme.of(context).colorScheme.onSurface
                          .withValues(alpha: 0.5),
              ),
              const SizedBox(width: 10),
              const Text('At least 8 characters'),
            ],
          ),
        ),
        const SizedBox(height: 22),
        GradientSubmitButton(label: 'Update Password', onPressed: _submit),
      ],
    );
  }
}

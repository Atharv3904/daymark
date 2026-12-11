import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:daymark_tracking/core/present/widgets/glass_card.dart';
import 'package:daymark_tracking/core/present/widgets/global_snackbar.dart';
import 'package:daymark_tracking/core/present/widgets/gradient_submit_button.dart';
import 'package:daymark_tracking/core/routes/routes.dart';
import 'package:daymark_tracking/core/theme/app_theme.dart';
import 'package:daymark_tracking/features/authethication/presentation/cubit/auth_session_cubit.dart';
import 'package:daymark_tracking/features/profile/domain/entity/profile_entity.dart';
import 'package:daymark_tracking/features/profile/domain/params/profile_params.dart';
import 'package:daymark_tracking/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:daymark_tracking/features/profile/presentation/cubit/profile_state.dart';

class ProfileSettingsForm extends StatefulWidget {
  const ProfileSettingsForm({super.key});

  @override
  State<ProfileSettingsForm> createState() => _ProfileSettingsFormState();
}

class _ProfileSettingsFormState extends State<ProfileSettingsForm> {
  String _themePreference = 'system';
  bool _globalNotifications = true;
  bool _dailyReminderEnabled = false;
  String? _dailyReminderTime;

  @override
  void initState() {
    super.initState();
    final ProfileSettingsEntity? settings = context
        .read<ProfileCubit>()
        .state
        .currentSettings;
    if (settings != null) {
      _themePreference = settings.themePreference;
      _globalNotifications = settings.globalNotificationsEnabled;
      _dailyReminderEnabled = settings.dailyReminderEnabled;
      _dailyReminderTime = settings.dailyReminderTime;
    }
  }

  Future<void> _pickReminderTime() async {
    final List<String> parts = (_dailyReminderTime ?? '09:00').split(':');
    final TimeOfDay initial = TimeOfDay(
      hour: int.tryParse(parts.first) ?? 9,
      minute: parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0,
    );
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked == null || !mounted) return;
    final String hh = picked.hour.toString().padLeft(2, '0');
    final String mm = picked.minute.toString().padLeft(2, '0');
    setState(() => _dailyReminderTime = '$hh:$mm');
  }

  Future<void> _confirmDeleteAccount() async {
    final String? confirmedPassword = await showDialog<String>(
      context: context,
      builder: (_) => const _DeleteAccountDialog(),
    );
    if (confirmedPassword == null || !mounted) return;
    await context.read<ProfileCubit>().deleteAccount(confirmedPassword);
  }

  void _save() {
    context.read<ProfileCubit>().updateSettings(
      UpdateProfileSettingsParams(
        themePreference: _themePreference,
        globalNotificationsEnabled: _globalNotifications,
        dailyReminderEnabled: _dailyReminderEnabled,
        dailyReminderTime: _dailyReminderTime,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (BuildContext context, ProfileState state) {
        if (state is ProfileError) {
          GlobalSnackbar.showError(state.failure.message, context: context);
        } else if (state is ProfileActionSuccess) {
          GlobalSnackbar.showSuccess(state.message, context: context);
          if (state.warning != null && state.warning!.isNotEmpty) {
            GlobalSnackbar.showInfo(state.warning!, context: context);
          }
        } else if (state is ProfileAccountDeleted) {
          GlobalSnackbar.showSuccess('Account deleted.', context: context);
          context.read<AuthSessionCubit>().expireSession();
        }
      },
      builder: (BuildContext context, ProfileState state) {
        final bool isSaving = state is ProfileSaving;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            GlassCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'Appearance',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      const Icon(Icons.dark_mode_outlined, size: 20),
                      const SizedBox(width: 12),
                      const Expanded(child: Text('Theme')),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          color: AppTheme.glassFill,
                          border: Border.all(color: AppTheme.glassBorder),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _themePreference,
                            items: const <DropdownMenuItem<String>>[
                              DropdownMenuItem<String>(
                                value: 'system',
                                child: Text('System'),
                              ),
                              DropdownMenuItem<String>(
                                value: 'light',
                                child: Text('Light'),
                              ),
                              DropdownMenuItem<String>(
                                value: 'dark',
                                child: Text('Dark'),
                              ),
                            ],
                            onChanged: isSaving
                                ? null
                                : (String? value) {
                                    if (value != null) {
                                      setState(() => _themePreference = value);
                                    }
                                  },
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            GlassCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'Preferences',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(
                      Icons.notifications_none_rounded,
                      size: 20,
                    ),
                    title: const Text('Global Notifications'),
                    value: _globalNotifications,
                    onChanged: isSaving
                        ? null
                        : (bool val) =>
                              setState(() => _globalNotifications = val),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(
                      Icons.calendar_today_outlined,
                      size: 20,
                    ),
                    title: const Text('Daily Reminder'),
                    value: _dailyReminderEnabled,
                    onChanged: isSaving
                        ? null
                        : (bool val) =>
                              setState(() => _dailyReminderEnabled = val),
                  ),
                  if (_dailyReminderEnabled)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.access_time_rounded, size: 20),
                      title: const Text('Reminder Time'),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          color: AppTheme.glassFill,
                          border: Border.all(color: AppTheme.glassBorder),
                        ),
                        child: Text(_dailyReminderTime ?? '09:00'),
                      ),
                      onTap: isSaving ? null : _pickReminderTime,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            GlassCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'Account',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.lock_outline_rounded, size: 20),
                    title: const Text('Change Password'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push(AppRoutes.changePassword),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppTheme.errorColor,
                      size: 20,
                    ),
                    title: const Text(
                      'Delete Account',
                      style: TextStyle(color: AppTheme.errorColor),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      color: AppTheme.errorColor,
                    ),
                    onTap: isSaving ? null : _confirmDeleteAccount,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            GradientSubmitButton(
              label: 'Save Settings',
              isLoading: isSaving,
              onPressed: _save,
            ),
          ],
        );
      },
    );
  }
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Delete Account'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text(
              'This action is permanent and cannot be undone. All of your tasks, insights, and profile data will be permanently deleted.',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Current Password',
                hintText: 'Enter your password to confirm',
              ),
              validator: (String? value) =>
                  (value ?? '').isEmpty ? 'Current password is required' : null,
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.of(context).pop(_passwordController.text);
            }
          },
          child: const Text('Delete'),
        ),
      ],
    );
  }
}

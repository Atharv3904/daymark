import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:daymark_tracking/core/present/widgets/glass_card.dart';
import 'package:daymark_tracking/core/present/widgets/global_snackbar.dart';
import 'package:daymark_tracking/core/present/widgets/gradient_submit_button.dart';
import 'package:daymark_tracking/core/routes/routes.dart';
import 'package:daymark_tracking/core/theme/app_theme.dart';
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
        .settings;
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
        if (state.status == ProfileStatus.error && state.failure != null) {
          GlobalSnackbar.showError(state.failure!.message, context: context);
        } else if (state.successMessage != null) {
          GlobalSnackbar.showSuccess(state.successMessage!, context: context);
        }
      },
      builder: (BuildContext context, ProfileState state) {
        final bool isSaving = state.status == ProfileStatus.saving;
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
                    onTap: () => GlobalSnackbar.showInfo(
                      'Account deletion is not enabled yet.',
                      context: context,
                    ),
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

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'package:daymark_tracking/core/present/widgets/glass_card.dart';
import 'package:daymark_tracking/core/present/widgets/glass_text_field.dart';
import 'package:daymark_tracking/core/present/widgets/global_snackbar.dart';
import 'package:daymark_tracking/core/present/widgets/gradient_submit_button.dart';
import 'package:daymark_tracking/features/profile/domain/entity/profile_entity.dart';
import 'package:daymark_tracking/features/profile/domain/params/profile_params.dart';
import 'package:daymark_tracking/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:daymark_tracking/features/profile/presentation/cubit/profile_state.dart';
import 'package:daymark_tracking/features/profile/presentation/widgets/profile_avatar.dart';

class EditProfileForm extends StatefulWidget {
  const EditProfileForm({super.key});

  @override
  State<EditProfileForm> createState() => _EditProfileFormState();
}

class _EditProfileFormState extends State<EditProfileForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  String _selectedTimezone = 'Asia/Kolkata';

  static const List<String> _commonTimezones = <String>[
    'Asia/Kolkata',
    'UTC',
    'America/New_York',
    'America/Los_Angeles',
    'Europe/London',
    'Asia/Tokyo',
  ];

  @override
  void initState() {
    super.initState();
    final ProfileEntity? profile = context.read<ProfileCubit>().state.profile;
    if (profile != null) {
      _nameController.text = profile.fullName ?? '';
      _emailController.text = profile.email;
      _selectedTimezone = profile.timezone;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _pickAndUploadPhoto() async {
    final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null || !mounted) return;
    await context.read<ProfileCubit>().uploadPhoto(
      UploadProfilePhotoParams(filePath: file.path, fileName: file.name),
    );
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<ProfileCubit>().updateProfile(
      UpdateProfileParams(
        fullName: _nameController.text.trim(),
        timezone: _selectedTimezone,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<String> timezoneOptions =
        _commonTimezones.contains(_selectedTimezone)
        ? _commonTimezones
        : <String>[_selectedTimezone, ..._commonTimezones];

    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (BuildContext context, ProfileState state) {
        if (state.status == ProfileStatus.error && state.failure != null) {
          GlobalSnackbar.showError(state.failure!.message, context: context);
        } else if (state.successMessage != null) {
          GlobalSnackbar.showSuccess(state.successMessage!, context: context);
          Navigator.of(context).maybePop();
        }
      },
      builder: (BuildContext context, ProfileState state) {
        final bool isSaving = state.status == ProfileStatus.saving;
        final ProfileEntity? profile = state.profile;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ProfileAvatar(
              photoUrl: profile?.profilePhotoUrl,
              radius: 50,
              onCameraTap: isSaving ? null : _pickAndUploadPhoto,
            ),
            if (profile?.profilePhotoUrl != null) ...<Widget>[
              const SizedBox(height: 8),
              Center(
                child: TextButton.icon(
                  onPressed: isSaving
                      ? null
                      : () => context.read<ProfileCubit>().deletePhoto(),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: const Text('Remove Photo'),
                ),
              ),
            ],
            const SizedBox(height: 20),
            GlassCard(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const _FieldLabel(
                      icon: Icons.person_outline_rounded,
                      label: 'Full Name',
                    ),
                    const SizedBox(height: 8),
                    GlassTextField(
                      controller: _nameController,
                      hintText: 'Enter your full name',
                      prefixIcon: Icons.badge_outlined,
                      validator: (String? value) {
                        final String trimmed = (value ?? '').trim();
                        if (trimmed.length > 120) {
                          return 'Full name must be at most 120 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    const _FieldLabel(
                      icon: Icons.mail_outline_rounded,
                      label: 'Email',
                    ),
                    const SizedBox(height: 8),
                    GlassTextField(
                      controller: _emailController,
                      hintText: 'Email Address',
                      prefixIcon: Icons.mail_outline_rounded,
                      readOnly: true,
                    ),
                    const SizedBox(height: 16),
                    const _FieldLabel(
                      icon: Icons.public_rounded,
                      label: 'Timezone',
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedTimezone,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.schedule_rounded, size: 20),
                      ),
                      items: timezoneOptions
                          .map(
                            (String tz) => DropdownMenuItem<String>(
                              value: tz,
                              child: Text(tz),
                            ),
                          )
                          .toList(),
                      onChanged: isSaving
                          ? null
                          : (String? value) {
                              if (value != null) {
                                setState(() => _selectedTimezone = value);
                              }
                            },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            GradientSubmitButton(
              label: 'Save Changes',
              isLoading: isSaving,
              onPressed: _save,
            ),
          ],
        );
      },
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FieldLabel({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 17),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
      ],
    );
  }
}

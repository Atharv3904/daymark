import 'dart:typed_data';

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
  XFile? _pickedFile;
  Uint8List? _previewBytes;

  static const int _maxPhotoBytes = 5 * 1024 * 1024;
  static const Set<String> _allowedExtensions = <String>{
    'jpg',
    'jpeg',
    'png',
    'webp',
  };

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
    final ProfileEntity? profile = context
        .read<ProfileCubit>()
        .state
        .currentProfile;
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

  Future<void> _showPhotoSourceSheet() async {
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from Gallery'),
                onTap: () =>
                    Navigator.of(sheetContext).pop(ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Take a Photo'),
                onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
              ),
            ],
          ),
        );
      },
    );
    if (source == null || !mounted) return;
    await _pickPhoto(source);
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final XFile? file = await _picker.pickImage(source: source);
    if (file == null || !mounted) return;

    final String name = file.name.isNotEmpty
        ? file.name
        : file.path.split('/').last;
    final int dotIndex = name.lastIndexOf('.');
    final String ext = dotIndex >= 0
        ? name.substring(dotIndex + 1).toLowerCase()
        : '';
    if (!_allowedExtensions.contains(ext)) {
      GlobalSnackbar.showError(
        'Please select a JPG, PNG, or WEBP image.',
        context: context,
      );
      return;
    }

    final Uint8List bytes = await file.readAsBytes();
    if (!mounted) return;
    if (bytes.length > _maxPhotoBytes) {
      GlobalSnackbar.showError(
        'Profile photo must be 5 MB or smaller.',
        context: context,
      );
      return;
    }

    setState(() {
      _pickedFile = file;
      _previewBytes = bytes;
    });
  }

  Future<void> _uploadPickedPhoto() async {
    final XFile? file = _pickedFile;
    if (file == null) return;
    await context.read<ProfileCubit>().uploadPhoto(
      UploadProfilePhotoParams(filePath: file.path, fileName: file.name),
    );
  }

  void _discardPickedPhoto() {
    setState(() {
      _pickedFile = null;
      _previewBytes = null;
    });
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
        if (state is ProfileError) {
          GlobalSnackbar.showError(state.failure.message, context: context);
        } else if (state is ProfileActionSuccess) {
          GlobalSnackbar.showSuccess(state.message, context: context);
          if (state.warning != null && state.warning!.isNotEmpty) {
            GlobalSnackbar.showInfo(state.warning!, context: context);
          }
          if (state.message == 'Profile photo updated.') {
            _discardPickedPhoto();
          } else if (state.message == 'Profile updated.') {
            Navigator.of(context).maybePop();
          }
        }
      },
      builder: (BuildContext context, ProfileState state) {
        final bool isSaving = state is ProfileSaving;
        final ProfileEntity? profile = state.currentProfile;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ProfileAvatar(
              photoUrl: profile?.profilePhotoUrl,
              previewBytes: _previewBytes,
              radius: 50,
              onCameraTap: isSaving ? null : _showPhotoSourceSheet,
            ),
            if (_previewBytes != null && _pickedFile != null) ...<Widget>[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  ElevatedButton.icon(
                    onPressed: isSaving ? null : _uploadPickedPhoto,
                    icon: const Icon(Icons.cloud_upload_outlined, size: 18),
                    label: const Text('Upload Photo'),
                  ),
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: isSaving ? null : _discardPickedPhoto,
                    child: const Text('Discard'),
                  ),
                ],
              ),
            ],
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
                    _buildFieldLabel(Icons.person_outline_rounded, 'Full Name'),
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
                    _buildFieldLabel(Icons.mail_outline_rounded, 'Email'),
                    const SizedBox(height: 8),
                    GlassTextField(
                      controller: _emailController,
                      hintText: 'Email Address',
                      prefixIcon: Icons.mail_outline_rounded,
                      readOnly: true,
                    ),
                    const SizedBox(height: 16),
                    _buildFieldLabel(Icons.public_rounded, 'Timezone'),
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

  Widget _buildFieldLabel(IconData icon, String label) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 17),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
      ],
    );
  }
}

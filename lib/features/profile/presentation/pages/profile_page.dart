import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:daymark_tracking/core/present/widgets/daymark_scaffold.dart';
import 'package:daymark_tracking/core/present/widgets/glass_card.dart';
import 'package:daymark_tracking/core/present/widgets/global_snackbar.dart';
import 'package:daymark_tracking/core/present/widgets/gradient_submit_button.dart';
import 'package:daymark_tracking/core/routes/routes.dart';
import 'package:daymark_tracking/core/theme/app_theme.dart';
import 'package:daymark_tracking/features/authethication/presentation/cubit/auth_session_cubit.dart';
import 'package:daymark_tracking/features/profile/domain/entity/profile_entity.dart';
import 'package:daymark_tracking/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:daymark_tracking/features/profile/presentation/cubit/profile_state.dart';
import 'package:daymark_tracking/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:daymark_tracking/features/profile/presentation/widgets/profile_menu_card.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ProfileCubit cubit = context.read<ProfileCubit>();
      if (cubit.state is ProfileInitial) {
        cubit.loadProfile();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DayMarkScaffold(
      title: 'Profile',
      trailingAction: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppTheme.glassFill,
          border: Border.all(color: AppTheme.glassBorder),
        ),
        child: IconButton(
          padding: EdgeInsets.zero,
          tooltip: 'Edit Profile',
          icon: const Icon(Icons.edit_outlined, size: 20),
          onPressed: () => context.push(AppRoutes.editProfile),
        ),
      ),
      child: BlocConsumer<ProfileCubit, ProfileState>(
        listener: (BuildContext context, ProfileState state) {
          if (state is ProfileError) {
            GlobalSnackbar.showError(state.failure.message, context: context);
          } else if (state is ProfileActionSuccess) {
            GlobalSnackbar.showSuccess(state.message, context: context);
          }
        },
        builder: (BuildContext context, ProfileState state) {
          final ProfileEntity? profile = state.currentProfile;
          if (state is ProfileLoading && profile == null) {
            return const Padding(
              padding: EdgeInsets.only(top: 120),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2.4)),
            );
          }

          if (state is ProfileError && profile == null) {
            return GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Unable to Load Profile',
                    style: Theme.of(context).textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(state.failure.message, textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                  GradientSubmitButton(
                    label: 'Retry',
                    onPressed: () => context.read<ProfileCubit>().loadProfile(),
                  ),
                ],
              ),
            );
          }

          if (profile == null) {
            return const SizedBox.shrink();
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ProfileAvatar(
                photoUrl: profile.profilePhotoUrl,
                onCameraTap: () => context.push(AppRoutes.editProfile),
              ),
              const SizedBox(height: 14),
              Text(
                profile.isIncomplete
                    ? 'Complete Your Profile'
                    : profile.fullName!,
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(fontSize: 22),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(profile.email, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: AppTheme.glassFill,
                    border: Border.all(color: AppTheme.glassBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(Icons.public_rounded, size: 15),
                      const SizedBox(width: 6),
                      Text(
                        profile.timezone,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ProfileMenuCard(
                items: <ProfileMenuOption>[
                  ProfileMenuOption(
                    icon: Icons.person_outline_rounded,
                    label: 'Account',
                    onTap: () => context.push(AppRoutes.editProfile),
                  ),
                  ProfileMenuOption(
                    icon: Icons.settings_outlined,
                    label: 'Settings',
                    onTap: () => context.push(AppRoutes.profileSettings),
                  ),
                  ProfileMenuOption(
                    icon: Icons.notifications_none_rounded,
                    label: 'Notifications',
                    onTap: () => context.push(AppRoutes.profileSettings),
                  ),
                  ProfileMenuOption(
                    icon: Icons.help_outline_rounded,
                    label: 'Help & Support',
                    onTap: () => GlobalSnackbar.showInfo(
                      'Support resources are coming soon.',
                      context: context,
                    ),
                  ),
                  ProfileMenuOption(
                    icon: Icons.info_outline_rounded,
                    label: 'About DayMark',
                    onTap: () => GlobalSnackbar.showInfo(
                      'DayMark Personal Productivity Tracker v1.0.0',
                      context: context,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              GradientSubmitButton(
                label: 'Logout',
                onPressed: () => context.read<AuthSessionCubit>().signOut(),
              ),
            ],
          );
        },
      ),
    );
  }
}

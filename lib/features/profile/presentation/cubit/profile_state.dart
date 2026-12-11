import 'package:equatable/equatable.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/profile/domain/entity/profile_entity.dart';

sealed class ProfileState extends Equatable {
  const ProfileState();

  ProfileEntity? get currentProfile => switch (this) {
    ProfileLoading(:final profile) => profile,
    ProfileLoaded(:final profile) => profile,
    ProfileSaving(:final profile) => profile,
    ProfileActionSuccess(:final profile) => profile,
    ProfileError(:final profile) => profile,
    ProfileAccountDeleted() => null,
    ProfileInitial() => null,
  };

  ProfileSettingsEntity? get currentSettings => switch (this) {
    ProfileLoading(:final settings) => settings,
    ProfileLoaded(:final settings) => settings,
    ProfileSaving(:final settings) => settings,
    ProfileActionSuccess(:final settings) => settings,
    ProfileError(:final settings) => settings,
    ProfileAccountDeleted() => null,
    ProfileInitial() => null,
  };

  @override
  List<Object?> get props => <Object?>[];
}

class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

class ProfileLoading extends ProfileState {
  final ProfileEntity? profile;
  final ProfileSettingsEntity? settings;

  const ProfileLoading({this.profile, this.settings});

  @override
  List<Object?> get props => <Object?>[profile, settings];
}

class ProfileLoaded extends ProfileState {
  final ProfileEntity profile;
  final ProfileSettingsEntity settings;

  const ProfileLoaded({required this.profile, required this.settings});

  @override
  List<Object?> get props => <Object?>[profile, settings];
}

class ProfileSaving extends ProfileState {
  final ProfileEntity profile;
  final ProfileSettingsEntity settings;

  const ProfileSaving({required this.profile, required this.settings});

  @override
  List<Object?> get props => <Object?>[profile, settings];
}

class ProfileActionSuccess extends ProfileState {
  final ProfileEntity profile;
  final ProfileSettingsEntity settings;
  final String message;
  final String? warning;

  const ProfileActionSuccess({
    required this.profile,
    required this.settings,
    required this.message,
    this.warning,
  });

  @override
  List<Object?> get props => <Object?>[profile, settings, message, warning];
}

class ProfileAccountDeleted extends ProfileState {
  const ProfileAccountDeleted();
}

class ProfileError extends ProfileState {
  final AppFailure failure;
  final ProfileEntity? profile;
  final ProfileSettingsEntity? settings;

  const ProfileError({required this.failure, this.profile, this.settings});

  @override
  List<Object?> get props => <Object?>[failure, profile, settings];
}

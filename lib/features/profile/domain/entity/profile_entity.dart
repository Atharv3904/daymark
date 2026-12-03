import 'package:equatable/equatable.dart';

class ProfileEntity extends Equatable {
  final String userId;
  final String email;
  final String? fullName;
  final String? profilePhotoUrl;
  final String timezone;
  final String themePreference;

  const ProfileEntity({
    required this.userId,
    required this.email,
    this.fullName,
    this.profilePhotoUrl,
    this.timezone = 'Asia/Kolkata',
    this.themePreference = 'system',
  });

  bool get isIncomplete => fullName == null || fullName!.trim().isEmpty;

  @override
  List<Object?> get props => <Object?>[
    userId,
    email,
    fullName,
    profilePhotoUrl,
    timezone,
    themePreference,
  ];
}

class ProfileSettingsEntity extends Equatable {
  final String timezone;
  final String themePreference;
  final bool globalNotificationsEnabled;
  final bool dailyReminderEnabled;
  final String? dailyReminderTime;

  const ProfileSettingsEntity({
    this.timezone = 'Asia/Kolkata',
    this.themePreference = 'system',
    this.globalNotificationsEnabled = true,
    this.dailyReminderEnabled = false,
    this.dailyReminderTime,
  });

  @override
  List<Object?> get props => <Object?>[
    timezone,
    themePreference,
    globalNotificationsEnabled,
    dailyReminderEnabled,
    dailyReminderTime,
  ];
}

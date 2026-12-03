import 'package:daymark_tracking/features/profile/domain/entity/profile_entity.dart';

class ProfileModel {
  final String userId;
  final String email;
  final String? fullName;
  final String? profilePhotoUrl;
  final String timezone;
  final String themePreference;

  const ProfileModel({
    required this.userId,
    required this.email,
    this.fullName,
    this.profilePhotoUrl,
    this.timezone = 'Asia/Kolkata',
    this.themePreference = 'system',
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      userId: (json['user_id'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      fullName: json['full_name'] as String?,
      profilePhotoUrl: json['profile_photo_url'] as String?,
      timezone: (json['timezone'] as String?) ?? 'Asia/Kolkata',
      themePreference: (json['theme_preference'] as String?) ?? 'system',
    );
  }

  ProfileEntity toEntity() {
    return ProfileEntity(
      userId: userId,
      email: email,
      fullName: fullName,
      profilePhotoUrl: profilePhotoUrl,
      timezone: timezone,
      themePreference: themePreference,
    );
  }
}

class ProfileSettingsModel {
  final String timezone;
  final String themePreference;
  final bool globalNotificationsEnabled;
  final bool dailyReminderEnabled;
  final String? dailyReminderTime;

  const ProfileSettingsModel({
    this.timezone = 'Asia/Kolkata',
    this.themePreference = 'system',
    this.globalNotificationsEnabled = true,
    this.dailyReminderEnabled = false,
    this.dailyReminderTime,
  });

  factory ProfileSettingsModel.fromJson(Map<String, dynamic> json) {
    return ProfileSettingsModel(
      timezone: (json['timezone'] as String?) ?? 'Asia/Kolkata',
      themePreference: (json['theme_preference'] as String?) ?? 'system',
      globalNotificationsEnabled:
          (json['global_notifications_enabled'] as bool?) ?? true,
      dailyReminderEnabled: (json['daily_reminder_enabled'] as bool?) ?? false,
      dailyReminderTime: json['daily_reminder_time'] as String?,
    );
  }

  ProfileSettingsEntity toEntity() {
    return ProfileSettingsEntity(
      timezone: timezone,
      themePreference: themePreference,
      globalNotificationsEnabled: globalNotificationsEnabled,
      dailyReminderEnabled: dailyReminderEnabled,
      dailyReminderTime: dailyReminderTime,
    );
  }
}

import 'package:equatable/equatable.dart';

class UpdateProfileParams extends Equatable {
  final String? fullName;
  final String? timezone;

  const UpdateProfileParams({this.fullName, this.timezone});

  @override
  List<Object?> get props => <Object?>[fullName, timezone];
}

class UpdateProfileSettingsParams extends Equatable {
  final String? timezone;
  final String? themePreference;
  final bool? globalNotificationsEnabled;
  final bool? dailyReminderEnabled;
  final String? dailyReminderTime;

  const UpdateProfileSettingsParams({
    this.timezone,
    this.themePreference,
    this.globalNotificationsEnabled,
    this.dailyReminderEnabled,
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

class UploadProfilePhotoParams extends Equatable {
  final String filePath;
  final String fileName;

  const UploadProfilePhotoParams({
    required this.filePath,
    required this.fileName,
  });

  @override
  List<Object?> get props => <Object?>[filePath, fileName];
}

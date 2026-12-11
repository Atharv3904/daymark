import 'package:dio/dio.dart';

import 'package:daymark_tracking/core/errors/exceptions/app_exception.dart';
import 'package:daymark_tracking/core/network/dio_client.dart';
import 'package:daymark_tracking/features/profile/data/datasource/profile_remote_datasource.dart';
import 'package:daymark_tracking/features/profile/data/model/profile_model.dart';
import 'package:daymark_tracking/features/profile/domain/params/profile_params.dart';

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final DioClient _client;

  ProfileRemoteDataSourceImpl(this._client);

  static const String _profilePath = '/api/v1/profile';
  static const String _photoPath = '/api/v1/profile/photo';
  static const String _settingsPath = '/api/v1/profile/settings';

  @override
  Future<ProfileModel> getProfile() async {
    try {
      final Response<dynamic> response = await _client.dio.get(_profilePath);
      return _parseProfile(response.data);
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<ProfileModel> updateProfile(UpdateProfileParams params) async {
    final Map<String, dynamic> body = <String, dynamic>{};
    if (params.fullName != null) {
      body['full_name'] = params.fullName;
    }
    if (params.timezone != null) {
      body['timezone'] = params.timezone;
    }

    try {
      final Response<dynamic> response = await _client.dio.patch(
        _profilePath,
        data: body,
      );
      return _parseProfile(response.data);
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<ProfileModel> uploadProfilePhoto(
    UploadProfilePhotoParams params,
  ) async {
    try {
      final MultipartFile multipartFile = await MultipartFile.fromFile(
        params.filePath,
        filename: params.fileName,
        contentType: _resolveImageMediaType(params.fileName, params.filePath),
      );
      final FormData formData = FormData.fromMap(<String, dynamic>{
        'file': multipartFile,
      });
      final Response<dynamic> response = await _client.dio.post(
        _photoPath,
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
          sendTimeout: const Duration(seconds: 45),
          receiveTimeout: const Duration(seconds: 45),
        ),
      );
      return _parseProfile(response.data);
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<ProfileModel> deleteProfilePhoto() async {
    try {
      final Response<dynamic> response = await _client.dio.delete(_photoPath);
      return _parseProfile(response.data);
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<ProfileSettingsModel> getProfileSettings() async {
    try {
      final Response<dynamic> response = await _client.dio.get(_settingsPath);
      return _parseSettings(response.data);
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<ProfileSettingsModel> updateProfileSettings(
    UpdateProfileSettingsParams params,
  ) async {
    final Map<String, dynamic> body = <String, dynamic>{};
    if (params.timezone != null) body['timezone'] = params.timezone;
    if (params.themePreference != null) {
      body['theme_preference'] = params.themePreference;
    }
    if (params.globalNotificationsEnabled != null) {
      body['global_notifications_enabled'] = params.globalNotificationsEnabled;
    }
    if (params.dailyReminderEnabled != null) {
      body['daily_reminder_enabled'] = params.dailyReminderEnabled;
    }
    if (params.dailyReminderTime != null) {
      body['daily_reminder_time'] = params.dailyReminderTime;
    }

    try {
      final Response<dynamic> response = await _client.dio.patch(
        _settingsPath,
        data: body,
      );
      return _parseSettings(response.data);
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  DioMediaType? _resolveImageMediaType(String fileName, String filePath) {
    final String source = fileName.isNotEmpty ? fileName : filePath;
    final int dotIndex = source.lastIndexOf('.');
    if (dotIndex < 0) return null;
    switch (source.substring(dotIndex + 1).toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return DioMediaType('image', 'jpeg');
      case 'png':
        return DioMediaType('image', 'png');
      case 'webp':
        return DioMediaType('image', 'webp');
      default:
        return null;
    }
  }

  ProfileModel _parseProfile(dynamic data) {
    if (data is Map<String, dynamic>) {
      return ProfileModel.fromJson(data);
    }
    throw const ParsingException('Unexpected profile payload.');
  }

  ProfileSettingsModel _parseSettings(dynamic data) {
    if (data is Map<String, dynamic>) {
      return ProfileSettingsModel.fromJson(data);
    }
    throw const ParsingException('Unexpected profile settings payload.');
  }
}

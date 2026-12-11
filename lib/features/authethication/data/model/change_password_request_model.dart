import 'package:daymark_tracking/features/authethication/domain/params/auth_params.dart';

class ChangePasswordRequestModel {
  final String currentPassword;
  final String newPassword;

  const ChangePasswordRequestModel({
    required this.currentPassword,
    required this.newPassword,
  });

  factory ChangePasswordRequestModel.fromParams(ChangePasswordParams params) {
    return ChangePasswordRequestModel(
      currentPassword: params.currentPassword,
      newPassword: params.newPassword,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'current_password': currentPassword,
    'new_password': newPassword,
  };
}

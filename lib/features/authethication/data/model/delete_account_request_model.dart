import 'package:daymark_tracking/features/authethication/domain/params/auth_params.dart';

class DeleteAccountRequestModel {
  final String password;

  const DeleteAccountRequestModel({required this.password});

  factory DeleteAccountRequestModel.fromParams(DeleteAccountParams params) {
    return DeleteAccountRequestModel(password: params.password);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{'password': password};
}

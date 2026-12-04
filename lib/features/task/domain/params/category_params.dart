import 'package:equatable/equatable.dart';

String? _validateCategoryName(String name) {
  final String trimmed = name.trim();
  if (trimmed.isEmpty) {
    return 'Category name cannot be empty.';
  }
  if (trimmed.length > 60) {
    return 'Category name must be at most 60 characters.';
  }
  return null;
}

class CreateCategoryParams extends Equatable {
  final String name;

  const CreateCategoryParams({required this.name});

  String? validate() => _validateCategoryName(name);

  @override
  List<Object?> get props => <Object?>[name];
}

class UpdateCategoryParams extends Equatable {
  final String categoryId;
  final String name;

  const UpdateCategoryParams({required this.categoryId, required this.name});

  String? validate() {
    if (categoryId.trim().isEmpty) {
      return 'Category ID is required.';
    }
    return _validateCategoryName(name);
  }

  @override
  List<Object?> get props => <Object?>[categoryId, name];
}

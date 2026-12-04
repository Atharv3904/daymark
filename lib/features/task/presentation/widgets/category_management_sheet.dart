import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:daymark_tracking/core/theme/app_theme.dart';
import 'package:daymark_tracking/features/task/domain/entity/category_entity.dart';
import 'package:daymark_tracking/features/task/domain/params/category_params.dart';
import 'package:daymark_tracking/features/task/presentation/cubit/task_cubit.dart';
import 'package:daymark_tracking/features/task/presentation/cubit/task_state.dart';

class CategoryManagementSheet extends StatefulWidget {
  const CategoryManagementSheet({super.key});

  @override
  State<CategoryManagementSheet> createState() =>
      _CategoryManagementSheetState();
}

class _CategoryManagementSheetState extends State<CategoryManagementSheet> {
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _addCategory() async {
    final String name = _nameController.text.trim();
    if (name.isEmpty) return;
    await context.read<TaskCubit>().createCategory(
      CreateCategoryParams(name: name),
    );
    if (mounted) _nameController.clear();
  }

  Future<void> _renameCategory(CategoryEntity category) async {
    final TextEditingController controller = TextEditingController(
      text: category.name,
    );
    final String? newName = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Rename Category'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Category name'),
          maxLength: 60,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (newName != null && newName.isNotEmpty && mounted) {
      await context.read<TaskCubit>().updateCategory(
        UpdateCategoryParams(categoryId: category.id, name: newName),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TaskState state = context.watch<TaskCubit>().state;
    final bool isSubmitting = state is TaskSubmitting;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Categories',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    hintText: 'New custom category',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: isSubmitting ? null : _addCategory,
                child: const Text('Add'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 280),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: state.currentCategories.length,
              itemBuilder: (BuildContext context, int index) {
                final CategoryEntity cat = state.currentCategories[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    cat.isBuiltIn
                        ? Icons.lock_outline_rounded
                        : Icons.label_outline_rounded,
                  ),
                  title: Text(cat.name),
                  trailing: cat.isBuiltIn
                      ? null
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            IconButton(
                              onPressed: isSubmitting
                                  ? null
                                  : () => _renameCategory(cat),
                              icon: const Icon(Icons.edit_outlined, size: 20),
                            ),
                            IconButton(
                              onPressed: isSubmitting
                                  ? null
                                  : () => context
                                        .read<TaskCubit>()
                                        .deleteCategory(cat.id),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: AppTheme.errorColor,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

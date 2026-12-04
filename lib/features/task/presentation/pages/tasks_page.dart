import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:daymark_tracking/core/present/widgets/global_snackbar.dart';
import 'package:daymark_tracking/core/theme/app_theme.dart';
import 'package:daymark_tracking/features/task/domain/entity/task_entity.dart';
import 'package:daymark_tracking/features/task/domain/params/task_params.dart';
import 'package:daymark_tracking/features/task/presentation/cubit/task_cubit.dart';
import 'package:daymark_tracking/features/task/presentation/cubit/task_state.dart';
import 'package:daymark_tracking/features/task/presentation/widgets/category_management_sheet.dart';
import 'package:daymark_tracking/features/task/presentation/widgets/task_detail_sheet.dart';
import 'package:daymark_tracking/features/task/presentation/widgets/task_empty_view.dart';
import 'package:daymark_tracking/features/task/presentation/widgets/task_error_view.dart';
import 'package:daymark_tracking/features/task/presentation/widgets/task_filter_bar.dart';
import 'package:daymark_tracking/features/task/presentation/widgets/task_form_sheet.dart';
import 'package:daymark_tracking/features/task/presentation/widgets/task_list_item.dart';

class TasksPage extends StatelessWidget {
  const TasksPage({super.key});

  Future<void> _openTaskForm(
    BuildContext context, {
    TaskEntity? existingTask,
  }) async {
    final TaskCubit cubit = context.read<TaskCubit>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => BlocProvider<TaskCubit>.value(
        value: cubit,
        child: TaskFormSheet(
          existingTask: existingTask,
          categories: cubit.state.currentCategories,
        ),
      ),
    );
  }

  Future<void> _openCategories(BuildContext context) async {
    final TaskCubit cubit = context.read<TaskCubit>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => BlocProvider<TaskCubit>.value(
        value: cubit,
        child: const CategoryManagementSheet(),
      ),
    );
  }

  Future<void> _openTaskDetail(BuildContext context, TaskEntity task) async {
    final TaskCubit cubit = context.read<TaskCubit>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) => TaskDetailSheet(
        task: task,
        onEdit: () {
          Navigator.of(sheetContext).pop();
          _openTaskForm(context, existingTask: task);
        },
        onToggleComplete: () {
          Navigator.of(sheetContext).pop();
          cubit.toggleTaskCompletion(task);
        },
        onDelete: () {
          Navigator.of(sheetContext).pop();
          cubit.deleteTask(task.id);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openTaskForm(context),
        backgroundColor: AppTheme.accentPurple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Task'),
      ),
      body: SafeArea(
        child: BlocConsumer<TaskCubit, TaskState>(
          listener: (BuildContext context, TaskState state) {
            if (state is TaskActionSuccess) {
              GlobalSnackbar.showSuccess(state.message, context: context);
            } else if (state is TaskError && state.tasks.isNotEmpty) {
              GlobalSnackbar.showError(state.failure.message, context: context);
            }
          },
          builder: (BuildContext context, TaskState state) {
            return RefreshIndicator(
              onRefresh: () =>
                  context.read<TaskCubit>().loadTasksAndCategories(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 96),
                children: _buildBody(context, theme, state),
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildBody(
    BuildContext context,
    ThemeData theme,
    TaskState state,
  ) {
    final TaskCubit cubit = context.read<TaskCubit>();
    final List<Widget> children = <Widget>[
      Row(
        children: <Widget>[
          Text(
            'Tasks',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => _openCategories(context),
            icon: const Icon(Icons.label_outline_rounded),
            tooltip: 'Manage Categories',
          ),
        ],
      ),
      const SizedBox(height: 12),
      TaskFilterBar(
        selectedStatus: state.currentFilter.status,
        selectedSort: state.currentSort,
        onStatusChanged: (TaskStatus? status) {
          cubit.applyFilter(
            GetTasksParams(
              status: status,
              dueDate: state.currentFilter.dueDate,
              categoryId: state.currentFilter.categoryId,
            ),
          );
        },
        onSortChanged: cubit.setSort,
      ),
      if (state is TaskSubmitting) ...<Widget>[
        const SizedBox(height: 8),
        const LinearProgressIndicator(minHeight: 2),
      ],
      const SizedBox(height: 14),
    ];

    if (state is TaskInitial || (state is TaskLoading && state.tasks.isEmpty)) {
      children.add(
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
      return children;
    }

    if (state is TaskError && state.tasks.isEmpty) {
      children.add(
        TaskErrorView(
          message: state.failure.message,
          onRetry: () => cubit.loadTasksAndCategories(),
        ),
      );
      return children;
    }

    if (state.currentTasks.isEmpty) {
      children.add(TaskEmptyView(onCreateTask: () => _openTaskForm(context)));
      return children;
    }

    for (final TaskEntity task in state.currentTasks) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: TaskListItem(
            task: task,
            onTap: () => _openTaskDetail(context, task),
            onToggleComplete: () => cubit.toggleTaskCompletion(task),
          ),
        ),
      );
    }

    return children;
  }
}

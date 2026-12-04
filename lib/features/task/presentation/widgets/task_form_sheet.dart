import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:daymark_tracking/core/theme/app_theme.dart';
import 'package:daymark_tracking/features/task/domain/entity/category_entity.dart';
import 'package:daymark_tracking/features/task/domain/entity/task_entity.dart';
import 'package:daymark_tracking/features/task/domain/params/task_params.dart';
import 'package:daymark_tracking/features/task/presentation/cubit/task_cubit.dart';
import 'package:daymark_tracking/features/task/presentation/cubit/task_state.dart';

class TaskFormSheet extends StatefulWidget {
  final TaskEntity? existingTask;
  final List<CategoryEntity> categories;

  const TaskFormSheet({super.key, this.existingTask, required this.categories});

  @override
  State<TaskFormSheet> createState() => _TaskFormSheetState();
}

class _TaskFormSheetState extends State<TaskFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  String? _categoryId;
  late TaskPriority _priority;
  late TaskStatus _status;
  DateTime? _startDate;
  DateTime? _dueDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  String? _validationError;

  bool get _isEditing => widget.existingTask != null;

  @override
  void initState() {
    super.initState();
    final TaskEntity? task = widget.existingTask;
    _titleController = TextEditingController(text: task?.title ?? '');
    _descriptionController = TextEditingController(
      text: task?.description ?? '',
    );
    _categoryId = task?.categoryId;
    _priority = task?.priority ?? TaskPriority.medium;
    _status = task?.status ?? TaskStatus.pending;
    _startDate = task?.startDate;
    _dueDate = task?.dueDate;
    _startTime = _parseTime(task?.startTime);
    _endTime = _parseTime(task?.endTime);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  TimeOfDay? _parseTime(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final List<String> parts = raw.split(':');
    if (parts.length < 2) return null;
    final int? h = int.tryParse(parts[0]);
    final int? m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return TimeOfDay(hour: h, minute: m);
  }

  String? _formatTime(TimeOfDay? time) {
    if (time == null) return null;
    final String hh = time.hour.toString().padLeft(2, '0');
    final String mm = time.minute.toString().padLeft(2, '0');
    return '$hh:$mm:00';
  }

  String _formatDateLabel(DateTime? date) {
    if (date == null) return 'Not set';
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _pickDate({required bool isStart}) async {
    final DateTime initial =
        (isStart ? _startDate : _dueDate) ?? DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
      } else {
        _dueDate = picked;
      }
      _validationError = null;
    });
  }

  Future<void> _pickTime({required bool isStart}) async {
    final TimeOfDay initial =
        (isStart ? _startTime : _endTime) ?? TimeOfDay.now();
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startTime = picked;
      } else {
        _endTime = picked;
      }
      _validationError = null;
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final TaskCubit cubit = context.read<TaskCubit>();
    if (cubit.state is TaskSubmitting) return;

    final String title = _titleController.text.trim();
    final String desc = _descriptionController.text.trim();
    final String? startTimeStr = _formatTime(_startTime);
    final String? endTimeStr = _formatTime(_endTime);

    if (!_isEditing) {
      final CreateTaskParams params = CreateTaskParams(
        title: title,
        description: desc.isEmpty ? null : desc,
        categoryId: _categoryId,
        startDate: _startDate,
        dueDate: _dueDate,
        startTime: startTimeStr,
        endTime: endTimeStr,
        priority: _priority,
      );
      final String? err = params.validate();
      if (err != null) {
        setState(() => _validationError = err);
        return;
      }
      await cubit.createTask(params);
    } else {
      final TaskEntity existing = widget.existingTask!;
      final UpdateTaskParams params = UpdateTaskParams(
        taskId: existing.id,
        title: title,
        description: desc.isEmpty ? null : desc,
        clearDescription: desc.isEmpty && existing.description != null,
        categoryId: _categoryId,
        clearCategoryId: _categoryId == null && existing.categoryId != null,
        startDate: _startDate,
        clearStartDate: _startDate == null && existing.startDate != null,
        dueDate: _dueDate,
        clearDueDate: _dueDate == null && existing.dueDate != null,
        startTime: startTimeStr,
        clearStartTime: startTimeStr == null && existing.startTime != null,
        endTime: endTimeStr,
        clearEndTime: endTimeStr == null && existing.endTime != null,
        priority: _priority,
        status: _status,
      );
      final String? err = params.validate();
      if (err != null) {
        setState(() => _validationError = err);
        return;
      }
      await cubit.updateTask(params);
    }

    if (mounted && cubit.state is TaskActionSuccess) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isSubmitting =
        context.watch<TaskCubit>().state is TaskSubmitting;
    final List<TaskStatus> allowedStatuses = _isEditing
        ? TaskStatus.values
              .where(
                (TaskStatus s) =>
                    widget.existingTask!.status.canTransitionTo(s),
              )
              .toList()
        : const <TaskStatus>[TaskStatus.pending];

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                _isEditing ? 'Edit Task' : 'New Task',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'What needs to be done?',
                ),
                maxLength: 200,
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Title is required.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: DropdownButtonFormField<TaskPriority>(
                      initialValue: _priority,
                      decoration: const InputDecoration(labelText: 'Priority'),
                      items: TaskPriority.values
                          .map(
                            (TaskPriority p) => DropdownMenuItem<TaskPriority>(
                              value: p,
                              child: Text(
                                p.name[0].toUpperCase() + p.name.substring(1),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (TaskPriority? value) {
                        if (value != null) setState(() => _priority = value);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      initialValue: _categoryId,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: <DropdownMenuItem<String?>>[
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('None'),
                        ),
                        ...widget.categories.map(
                          (CategoryEntity c) => DropdownMenuItem<String?>(
                            value: c.id,
                            child: Text(c.name),
                          ),
                        ),
                      ],
                      onChanged: (String? value) {
                        setState(() => _categoryId = value);
                      },
                    ),
                  ),
                ],
              ),
              if (_isEditing) ...<Widget>[
                const SizedBox(height: 12),
                DropdownButtonFormField<TaskStatus>(
                  initialValue: _status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: allowedStatuses
                      .map(
                        (TaskStatus s) => DropdownMenuItem<TaskStatus>(
                          value: s,
                          child: Text(s.apiValue.replaceAll('_', ' ')),
                        ),
                      )
                      .toList(),
                  onChanged: (TaskStatus? value) {
                    if (value != null) setState(() => _status = value);
                  },
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickDate(isStart: true),
                      icon: const Icon(Icons.event_outlined, size: 18),
                      label: Text('Start: ${_formatDateLabel(_startDate)}'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickDate(isStart: false),
                      icon: const Icon(
                        Icons.event_available_outlined,
                        size: 18,
                      ),
                      label: Text('Due: ${_formatDateLabel(_dueDate)}'),
                    ),
                  ),
                ],
              ),
              if (_dueDate == null) ...<Widget>[
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: theme.textTheme.bodyMedium?.color,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Tasks without a due date remain valid, but are excluded from Dashboard daily metrics and Upcoming Tasks.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.textTheme.bodyMedium?.color,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickTime(isStart: true),
                      icon: const Icon(Icons.schedule_outlined, size: 18),
                      label: Text(
                        _startTime == null
                            ? 'Start Time'
                            : _startTime!.format(context),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickTime(isStart: false),
                      icon: const Icon(Icons.schedule_rounded, size: 18),
                      label: Text(
                        _endTime == null
                            ? 'End Time'
                            : _endTime!.format(context),
                      ),
                    ),
                  ),
                ],
              ),
              if (_validationError != null) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                  _validationError!,
                  style: const TextStyle(color: AppTheme.errorColor),
                ),
              ],
              const SizedBox(height: 18),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryButtonGradient,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: ElevatedButton(
                  onPressed: isSubmitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          _isEditing ? 'Save Changes' : 'Create Task',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

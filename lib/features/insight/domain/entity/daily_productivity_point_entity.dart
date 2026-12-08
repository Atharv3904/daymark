import 'package:equatable/equatable.dart';

class DailyProductivityPointEntity extends Equatable {
  final DateTime date;
  final String dayLabel;
  final int eligibleTasks;
  final int completedTasks;
  final int? completionPercentage;
  final bool isProductive;

  const DailyProductivityPointEntity({
    required this.date,
    required this.dayLabel,
    required this.eligibleTasks,
    required this.completedTasks,
    this.completionPercentage,
    required this.isProductive,
  });

  @override
  List<Object?> get props => <Object?>[
    date,
    dayLabel,
    eligibleTasks,
    completedTasks,
    completionPercentage,
    isProductive,
  ];
}

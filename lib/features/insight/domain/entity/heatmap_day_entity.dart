import 'package:equatable/equatable.dart';

class HeatmapDayEntity extends Equatable {
  final DateTime date;
  final int eligibleTasks;
  final int completedTasks;
  final int? completionPercentage;
  final bool isProductive;

  const HeatmapDayEntity({
    required this.date,
    required this.eligibleTasks,
    required this.completedTasks,
    this.completionPercentage,
    required this.isProductive,
  });

  @override
  List<Object?> get props => <Object?>[
    date,
    eligibleTasks,
    completedTasks,
    completionPercentage,
    isProductive,
  ];
}

import 'package:equatable/equatable.dart';

class StreakSummaryEntity extends Equatable {
  final int currentStreak;
  final int longestStreak;
  final int totalProductiveDays;

  const StreakSummaryEntity({
    required this.currentStreak,
    required this.longestStreak,
    required this.totalProductiveDays,
  });

  @override
  List<Object?> get props => <Object?>[
    currentStreak,
    longestStreak,
    totalProductiveDays,
  ];
}

import 'package:equatable/equatable.dart';

class GetProductivityOverviewParams extends Equatable {
  final DateTime? date;

  const GetProductivityOverviewParams({this.date});

  @override
  List<Object?> get props => <Object?>[date];
}

class GetWeeklyProductivityParams extends Equatable {
  final DateTime? date;

  const GetWeeklyProductivityParams({this.date});

  @override
  List<Object?> get props => <Object?>[date];
}

class GetProductivityHeatmapParams extends Equatable {
  final DateTime? startDate;
  final DateTime? endDate;

  const GetProductivityHeatmapParams({this.startDate, this.endDate});

  String? validate() {
    if (startDate != null && endDate != null) {
      final DateTime normalizedStart = DateTime(
        startDate!.year,
        startDate!.month,
        startDate!.day,
      );
      final DateTime normalizedEnd = DateTime(
        endDate!.year,
        endDate!.month,
        endDate!.day,
      );
      if (normalizedStart.isAfter(normalizedEnd)) {
        return 'Start date must be on or before end date.';
      }
    }
    return null;
  }

  @override
  List<Object?> get props => <Object?>[startDate, endDate];
}

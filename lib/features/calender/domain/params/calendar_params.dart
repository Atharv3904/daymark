import 'package:equatable/equatable.dart';

class GetCalendarMonthParams extends Equatable {
  final int year;
  final int month;

  const GetCalendarMonthParams({required this.year, required this.month});

  String? validate() {
    if (month < 1 || month > 12) {
      return 'Month must be between 1 and 12.';
    }
    if (year < 1970 || year > 2100) {
      return 'Year must be between 1970 and 2100.';
    }
    return null;
  }

  @override
  List<Object?> get props => <Object?>[year, month];
}

class GetCalendarWeekParams extends Equatable {
  final DateTime date;

  const GetCalendarWeekParams({required this.date});

  @override
  List<Object?> get props => <Object?>[date];
}

class GetCalendarDayParams extends Equatable {
  final DateTime date;

  const GetCalendarDayParams({required this.date});

  @override
  List<Object?> get props => <Object?>[date];
}

class ManualDayCompletionParams extends Equatable {
  final DateTime date;

  const ManualDayCompletionParams({required this.date});

  @override
  List<Object?> get props => <Object?>[date];
}

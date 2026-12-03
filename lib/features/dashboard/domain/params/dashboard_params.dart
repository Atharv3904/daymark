import 'package:equatable/equatable.dart';

class GetDashboardParams extends Equatable {
  final DateTime? date;

  const GetDashboardParams({this.date});

  Map<String, dynamic> toQueryParameters() {
    if (date == null) {
      return const <String, dynamic>{};
    }
    final String y = date!.year.toString().padLeft(4, '0');
    final String m = date!.month.toString().padLeft(2, '0');
    final String d = date!.day.toString().padLeft(2, '0');
    return <String, dynamic>{'date': '$y-$m-$d'};
  }

  @override
  List<Object?> get props => <Object?>[date];
}

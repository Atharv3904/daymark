import 'package:equatable/equatable.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/dashboard/domain/entity/dashboard_entity.dart';

sealed class DashboardState extends Equatable {
  const DashboardState();

  DashboardEntity? get currentDashboard => switch (this) {
    DashboardInitial() => null,
    DashboardLoading(:final DashboardEntity? dashboard) => dashboard,
    DashboardLoaded(:final DashboardEntity dashboard) => dashboard,
    DashboardRefreshing(:final DashboardEntity dashboard) => dashboard,
    DashboardError(:final DashboardEntity? dashboard) => dashboard,
  };

  @override
  List<Object?> get props => <Object?>[];
}

class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

class DashboardLoading extends DashboardState {
  final DashboardEntity? dashboard;

  const DashboardLoading({this.dashboard});

  @override
  List<Object?> get props => <Object?>[dashboard];
}

class DashboardLoaded extends DashboardState {
  final DashboardEntity dashboard;

  const DashboardLoaded({required this.dashboard});

  @override
  List<Object?> get props => <Object?>[dashboard];
}

class DashboardRefreshing extends DashboardState {
  final DashboardEntity dashboard;

  const DashboardRefreshing({required this.dashboard});

  @override
  List<Object?> get props => <Object?>[dashboard];
}

class DashboardError extends DashboardState {
  final AppFailure failure;
  final DashboardEntity? dashboard;

  const DashboardError({required this.failure, this.dashboard});

  @override
  List<Object?> get props => <Object?>[failure, dashboard];
}

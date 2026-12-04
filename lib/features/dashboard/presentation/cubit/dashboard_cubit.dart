import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/dashboard/domain/entity/dashboard_entity.dart';
import 'package:daymark_tracking/features/dashboard/domain/params/dashboard_params.dart';
import 'package:daymark_tracking/features/dashboard/domain/usecases/get_dashboard_usecase.dart';
import 'package:daymark_tracking/features/dashboard/presentation/cubit/dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  final GetDashboardUseCase _getDashboardUseCase;
  DateTime? _selectedDate;

  DashboardCubit(this._getDashboardUseCase) : super(const DashboardInitial());

  Future<void> loadDashboard({DateTime? date}) async {
    if (state is DashboardLoading || state is DashboardRefreshing) {
      return;
    }
    _selectedDate = date ?? _selectedDate;
    final DashboardEntity? previous = state.currentDashboard;
    if (previous != null) {
      emit(DashboardRefreshing(dashboard: previous));
    } else {
      emit(const DashboardLoading());
    }

    final result = await _getDashboardUseCase.execute(
      GetDashboardParams(date: _selectedDate),
    );
    result.fold(
      (AppFailure failure) =>
          emit(DashboardError(failure: failure, dashboard: previous)),
      (DashboardEntity dashboard) =>
          emit(DashboardLoaded(dashboard: dashboard)),
    );
  }

  Future<void> refresh() => loadDashboard(date: _selectedDate);

  void reset() {
    _selectedDate = null;
    emit(const DashboardInitial());
  }
}

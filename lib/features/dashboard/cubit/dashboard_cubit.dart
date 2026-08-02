import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/request_model.dart';
import '../repository/dashboard_repository.dart';
import 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit({required DashboardRepository repository})
      : _repo = repository,
        super(const DashboardInitial()) {
    _subscribe();
  }

  final DashboardRepository _repo;
  StreamSubscription<Map<String, int>>? _statsSub;
  StreamSubscription<List<RequestModel>>? _requestsSub;

  Map<String, int> _stats = {};
  List<RequestModel> _recentRequests = [];

  void _subscribe() {
    emit(const DashboardLoading());

    _statsSub = _repo.watchStats().listen(
      (stats) {
        _stats = stats;
        _tryEmitLoaded();
      },
      onError: (e) => emit(DashboardError(e.toString())),
    );

    _requestsSub = _repo.watchRecentRequests().listen(
      (requests) {
        _recentRequests = requests;
        _tryEmitLoaded();
      },
      onError: (e) => emit(DashboardError(e.toString())),
    );
  }

  void _tryEmitLoaded() {
    if (!isClosed) {
      emit(DashboardLoaded(stats: _stats, recentRequests: _recentRequests));
    }
  }

  @override
  Future<void> close() {
    _statsSub?.cancel();
    _requestsSub?.cancel();
    return super.close();
  }
}

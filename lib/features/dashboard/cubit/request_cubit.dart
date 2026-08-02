import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/request_model.dart';
import '../repository/request_repository.dart';
import 'request_state.dart';

class RequestCubit extends Cubit<RequestState> {
  RequestCubit({required RequestRepository repository})
      : _repo = repository,
        super(const RequestInitial()) {
    _subscribe();
  }

  final RequestRepository _repo;
  StreamSubscription<List<RequestModel>>? _sub;

  void _subscribe() {
    emit(const RequestLoading());
    _sub = _repo.watchAll().listen(
      (list) => emit(RequestLoaded(list)),
      onError: (e) => emit(RequestError(e.toString())),
    );
  }

  Future<void> approve(String id) => _updateStatus(id, RequestStatus.approved);
  Future<void> reject(String id) => _updateStatus(id, RequestStatus.rejected);

  Future<void> _updateStatus(String id, RequestStatus status) async {
    try {
      await _repo.updateStatus(id, status);
    } catch (e) {
      emit(RequestError(e.toString()));
    }
  }

  Future<void> updatePaymentStatus(String id, bool isPaid) async {
    try {
      await _repo.updatePaymentStatus(id, isPaid);
    } catch (e) {
      emit(RequestError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}

import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/user_model.dart';
import '../repository/student_repository.dart';
import 'student_state.dart';

class StudentCubit extends Cubit<StudentState> {
  StudentCubit({required StudentRepository repository})
      : _repo = repository,
        super(const StudentInitial()) {
    _subscribe();
  }

  final StudentRepository _repo;
  StreamSubscription<List<UserModel>>? _sub;

  void _subscribe() {
    emit(const StudentLoading());
    _sub = _repo.watchAll().listen(
      (list) => emit(StudentLoaded(list)),
      onError: (e) => emit(StudentError(e.toString())),
    );
  }

  Future<void> setDisabled(String uid, bool isDisabled) async {
    try {
      await _repo.setDisabled(uid, isDisabled);
      // Stream listener will emit the new StudentLoaded automatically
    } catch (e) {
      emit(StudentError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}

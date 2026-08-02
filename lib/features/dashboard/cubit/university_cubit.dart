import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/university_model.dart';
import '../repository/university_repository.dart';
import 'university_state.dart';

class UniversityCubit extends Cubit<UniversityState> {
  UniversityCubit({required UniversityRepository repository})
      : _repo = repository,
        super(const UniversityInitial()) {
    _subscribe();
  }

  final UniversityRepository _repo;
  StreamSubscription<List<UniversityModel>>? _sub;

  // Keep last loaded list so we can emit ActionInProgress without losing data
  List<UniversityModel> _current = [];

  void _subscribe() {
    emit(const UniversityLoading());
    _sub = _repo.watchAll().listen(
      (list) {
        _current = list;
        emit(UniversityLoaded(list));
      },
      onError: (e) => emit(UniversityError(e.toString())),
    );
  }

  Future<void> add(UniversityModel university, {Uint8List? imageBytes}) async {
    emit(UniversityActionInProgress(_current));
    try {
      var finalUniversity = university;
      if (imageBytes != null) {
        final url = await _repo.uploadImage('universities', university.name, imageBytes);
        finalUniversity = UniversityModel(
          id: university.id,
          name: university.name,
          logoUrl: url,
          courseCount: university.courseCount,
        );
      }
      await _repo.add(finalUniversity);
      // Stream will auto-emit the new state
    } catch (e) {
      emit(UniversityError(e.toString()));
    }
  }

  Future<void> update(String id, Map<String, dynamic> data, {Uint8List? imageBytes}) async {
    emit(UniversityActionInProgress(_current));
    try {
      if (imageBytes != null) {
        final name = data['name'] ?? 'university';
        final url = await _repo.uploadImage('universities', name, imageBytes);
        data['logoUrl'] = url;
      }
      await _repo.update(id, data);
    } catch (e) {
      emit(UniversityError(e.toString()));
    }
  }

  Future<void> delete(String id) async {
    emit(UniversityActionInProgress(_current));
    try {
      await _repo.delete(id);
    } catch (e) {
      emit(UniversityError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}

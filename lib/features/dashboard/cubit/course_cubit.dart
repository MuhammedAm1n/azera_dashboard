import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/course_model.dart';
import '../repository/course_repository.dart';
import 'course_state.dart';

class CourseCubit extends Cubit<CourseState> {
  CourseCubit({required CourseRepository repository})
      : _repo = repository,
        super(const CourseInitial()) {
    _subscribe();
  }

  final CourseRepository _repo;
  StreamSubscription<List<CourseModel>>? _sub;
  List<CourseModel> _current = [];

  void _subscribe() {
    emit(const CourseLoading());
    _sub = _repo.watchAll().listen(
      (list) {
        _current = list;
        emit(CourseLoaded(list));
      },
      onError: (e) => emit(CourseError(e.toString())),
    );
  }

  Future<void> add(CourseModel course, {Uint8List? imageBytes}) async {
    emit(CourseActionInProgress(_current));
    try {
      var finalCourse = course;
      if (imageBytes != null) {
        final url = await _repo.uploadImage('courses', course.title, imageBytes);
        finalCourse = CourseModel(
          id: course.id,
          title: course.title,
          description: course.description,
          universityId: course.universityId,
          universityName: course.universityName,
          category: course.category,
          lessonCount: course.lessonCount,
          enrolledCount: course.enrolledCount,
          isLocked: course.isLocked,
          price: course.price,
          salePrice: course.salePrice,
          thumbnailUrl: url,
        );
      }
      await _repo.add(finalCourse);
    } catch (e) {
      emit(CourseError(e.toString()));
    }
  }

  Future<void> update(String id, Map<String, dynamic> data, {Uint8List? imageBytes}) async {
    emit(CourseActionInProgress(_current));
    try {
      if (imageBytes != null) {
        final name = data['title'] ?? 'course';
        final url = await _repo.uploadImage('courses', name, imageBytes);
        data['thumbnailUrl'] = url;
      }
      await _repo.update(id, data);
    } catch (e) {
      emit(CourseError(e.toString()));
    }
  }

  Future<void> delete(String id) async {
    emit(CourseActionInProgress(_current));
    try {
      await _repo.delete(id);
    } catch (e) {
      emit(CourseError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}

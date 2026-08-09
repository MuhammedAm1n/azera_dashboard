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

  Future<void> add(CourseModel course, {Uint8List? imageBytes, Uint8List? logoBytes}) async {
    emit(CourseActionInProgress(_current));
    try {
      var finalCourse = course;
      if (imageBytes != null || logoBytes != null) {
        final url = imageBytes != null ? await _repo.uploadImage('courses', course.title, imageBytes) : null;
        final logoUrl = logoBytes != null ? await _repo.uploadImage('course_logos', course.title, logoBytes) : null;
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
          thumbnailUrl: url ?? course.thumbnailUrl,
          logoUrl: logoUrl ?? course.logoUrl,
        );
      }
      await _repo.add(finalCourse);
    } catch (e) {
      emit(CourseError(e.toString()));
    }
  }

  Future<void> update(String id, Map<String, dynamic> data, {Uint8List? imageBytes, Uint8List? logoBytes}) async {
    emit(CourseActionInProgress(_current));
    try {
      final name = data['title'] ?? 'course';
      if (imageBytes != null) {
        final url = await _repo.uploadImage('courses', name, imageBytes);
        data['thumbnailUrl'] = url;
      }
      if (logoBytes != null) {
        final logoUrl = await _repo.uploadImage('course_logos', name, logoBytes);
        data['logoUrl'] = logoUrl;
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

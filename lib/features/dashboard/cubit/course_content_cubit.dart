import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/content_model.dart';
import '../repository/course_content_repository.dart';
import 'course_content_state.dart';

class CourseContentCubit extends Cubit<CourseContentState> {
  CourseContentCubit({
    required CourseContentRepository repository,
    required String courseId,
  })  : _repo = repository,
        _courseId = courseId,
        super(const CourseContentInitial()) {
    _subscribe();
  }

  final CourseContentRepository _repo;
  final String _courseId;
  StreamSubscription<List<ChapterModel>>? _sub;
  List<ChapterModel> _current = [];

  void _subscribe() {
    emit(const CourseContentLoading());
    _sub = _repo.watchChapters(_courseId).listen(
      (chapters) {
        _current = chapters;
        emit(CourseContentLoaded(chapters));
      },
      onError: (e) => emit(CourseContentError(e.toString())),
    );
  }

  Future<void> addChapter(ChapterModel chapter) async {
    emit(CourseContentActionInProgress(_current));
    try {
      await _repo.addChapter(_courseId, chapter);
    } catch (e) {
      emit(CourseContentError(e.toString()));
    }
  }

  Future<void> updateChapter(String chapterId, Map<String, dynamic> data) async {
    emit(CourseContentActionInProgress(_current));
    try {
      await _repo.updateChapter(_courseId, chapterId, data);
    } catch (e) {
      emit(CourseContentError(e.toString()));
    }
  }

  Future<void> deleteChapter(String chapterId) async {
    emit(CourseContentActionInProgress(_current));
    try {
      await _repo.deleteChapter(_courseId, chapterId);
    } catch (e) {
      emit(CourseContentError(e.toString()));
    }
  }

  Future<void> reorderChapters(List<ChapterModel> chapters) async {
    emit(CourseContentActionInProgress(_current));
    try {
      await _repo.reorderChapters(_courseId, chapters);
    } catch (e) {
      emit(CourseContentError(e.toString()));
    }
  }

  Future<void> addLesson(String chapterId, LessonModel lesson) async {
    emit(CourseContentActionInProgress(_current));
    try {
      await _repo.addLesson(_courseId, chapterId, lesson);
    } catch (e) {
      emit(CourseContentError(e.toString()));
    }
  }

  Future<void> updateLesson(String chapterId, LessonModel lesson) async {
    emit(CourseContentActionInProgress(_current));
    try {
      await _repo.updateLesson(_courseId, chapterId, lesson);
    } catch (e) {
      emit(CourseContentError(e.toString()));
    }
  }

  Future<void> deleteLesson(String chapterId, String lessonId) async {
    emit(CourseContentActionInProgress(_current));
    try {
      await _repo.deleteLesson(_courseId, chapterId, lessonId);
    } catch (e) {
      emit(CourseContentError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}

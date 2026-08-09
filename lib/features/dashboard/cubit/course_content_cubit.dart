import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/models/content_model.dart';
import '../repository/course_content_repository.dart';
import 'course_content_state.dart';

class CourseContentCubit extends Cubit<CourseContentState> {
  CourseContentCubit({
    required CourseContentRepository repository,
    required String courseId,
  }) : _repo = repository,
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
    _sub = _repo.watchChapters(_courseId).listen((chapters) {
      _current = chapters;
      emit(CourseContentLoaded(chapters));
    }, onError: (e) => emit(CourseContentError(e.toString())));
  }

  Future<void> addChapter(ChapterModel chapter) async {
    emit(CourseContentActionInProgress(_current));
    try {
      final newOrder = _current.length;
      await _repo.addChapter(_courseId, chapter.copyWith(order: newOrder));
    } catch (e) {
      emit(CourseContentError(e.toString()));
    }
  }

  Future<void> updateChapter(
    String chapterId,
    Map<String, dynamic> data,
  ) async {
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
    _current = chapters; // Optimistic update to prevent UI flicker
    emit(CourseContentActionInProgress(_current));
    try {
      await _repo.reorderChapters(_courseId, chapters);
    } catch (e) {
      emit(CourseContentError(e.toString()));
    }
  }

  Future<void> addLesson(
    String chapterId,
    LessonModel lesson, {
    List<PlatformFile>? newPdfFiles,
    PlatformFile? newThumbnail,
  }) async {
    emit(CourseContentActionInProgress(_current));
    try {
      int newOrder = 0;
      try {
        final targetChapter = _current.firstWhere((c) => c.id == chapterId);
        newOrder = targetChapter.lessons.length;
      } catch (_) {}

      final lessonWithOrder = lesson.copyWith(order: newOrder);
      final updatedLesson = await _processFiles(
        lessonWithOrder,
        newPdfFiles,
        newThumbnail,
      );
      await _repo.addLesson(_courseId, chapterId, updatedLesson);
    } catch (e) {
      emit(CourseContentError(e.toString()));
    }
  }

  Future<void> updateLesson(
    String chapterId,
    LessonModel lesson, {
    List<PlatformFile>? newPdfFiles,
    PlatformFile? newThumbnail,
  }) async {
    emit(CourseContentActionInProgress(_current));
    try {
      final updatedLesson = await _processFiles(
        lesson,
        newPdfFiles,
        newThumbnail,
      );
      await _repo.updateLesson(_courseId, chapterId, updatedLesson);
    } catch (e) {
      emit(CourseContentError(e.toString()));
    }
  }

  Future<LessonModel> _processFiles(
    LessonModel lesson,
    List<PlatformFile>? newPdfFiles,
    PlatformFile? newThumbnail,
  ) async {
    List<String> pdfAttachments = List.from(lesson.pdfAttachments);
    String? thumbnailUrl = lesson.thumbnailUrl;

    if (newPdfFiles != null && newPdfFiles.isNotEmpty) {
      for (var file in newPdfFiles) {
        if (file.bytes != null) {
          final url = await _repo.uploadFile(
            'courses/$_courseId/lessons/${lesson.id}/pdfs',
            file.name.split('.').first,
            file.bytes!,
            file.extension ?? 'pdf',
            'application/pdf',
          );
          pdfAttachments.add(url);
        }
      }
    }

    if (newThumbnail != null && newThumbnail.bytes != null) {
      thumbnailUrl = await _repo.uploadFile(
        'courses/$_courseId/lessons/${lesson.id}/thumbnails',
        newThumbnail.name.split('.').first,
        newThumbnail.bytes!,
        newThumbnail.extension ?? 'jpg',
        'image/${newThumbnail.extension ?? 'jpeg'}',
      );
    }

    return lesson.copyWith(
      pdfAttachments: pdfAttachments,
      thumbnailUrl: thumbnailUrl,
    );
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

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/models/content_model.dart';

class CourseContentRepository {
  CourseContentRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _chaptersRef(String courseId) =>
      _db.collection('courses').doc(courseId).collection('chapters');

  Stream<List<ChapterModel>> watchChapters(String courseId) async* {
    await for (final snap in _chaptersRef(courseId).orderBy('order').snapshots()) {
      final chapters = await Future.wait(snap.docs.map((doc) async {
        final lessonsSnap = await doc.reference.collection('lessons').orderBy('order').get();
        final data = doc.data();
        return ChapterModel(
          id: doc.id,
          title: data['title'] ?? '',
          isLocked: data['isLocked'] ?? false,
          isHidden: data['isHidden'] ?? false,
          order: data['order'] ?? 0,
          lessons: lessonsSnap.docs
              .map((l) => LessonModel.fromMap(l.data(), l.id))
              .toList(),
        );
      }));
      yield chapters;
    }
  }

  Future<void> addChapter(String courseId, ChapterModel chapter) async {
    final ref = _chaptersRef(courseId).doc();
    await ref.set({...chapter.toMap(), 'id': ref.id});
  }

  Future<void> updateChapter(String courseId, String chapterId, Map<String, dynamic> data) async {
    await _chaptersRef(courseId).doc(chapterId).update(data);
  }

  Future<void> deleteChapter(String courseId, String chapterId) async {
    await _chaptersRef(courseId).doc(chapterId).delete();
  }

  Future<void> reorderChapters(String courseId, List<ChapterModel> chapters) async {
    final batch = _db.batch();
    for (int i = 0; i < chapters.length; i++) {
      final doc = _chaptersRef(courseId).doc(chapters[i].id);
      batch.update(doc, {'order': i});
    }
    await batch.commit();
  }

  Future<void> addLesson(String courseId, String chapterId, LessonModel lesson) async {
    final doc = _chaptersRef(courseId).doc(chapterId);
    final lessonRef = doc.collection('lessons').doc();
    
    final batch = _db.batch();
    batch.set(lessonRef, {'id': lessonRef.id, ...lesson.toMap()});
    batch.update(doc, {'updatedAt': FieldValue.serverTimestamp()});
    await batch.commit();
  }

  Future<void> updateLesson(String courseId, String chapterId, LessonModel lesson) async {
    final doc = _chaptersRef(courseId).doc(chapterId);
    final lessonRef = doc.collection('lessons').doc(lesson.id);
    
    final batch = _db.batch();
    batch.update(lessonRef, lesson.toMap());
    batch.update(doc, {'updatedAt': FieldValue.serverTimestamp()});
    await batch.commit();
  }

  Future<void> deleteLesson(String courseId, String chapterId, String lessonId) async {
    final doc = _chaptersRef(courseId).doc(chapterId);
    final lessonRef = doc.collection('lessons').doc(lessonId);
    
    final batch = _db.batch();
    batch.delete(lessonRef);
    batch.update(doc, {'updatedAt': FieldValue.serverTimestamp()});
    await batch.commit();
  }
}

import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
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
    await ref.set({
      ...chapter.toMap(), 
      'id': ref.id, 
      'courseId': courseId,
      'lessonCount': 0,
      'createdAt': FieldValue.serverTimestamp()
    });
  }

  Future<void> updateChapter(String courseId, String chapterId, Map<String, dynamic> data) async {
    await _chaptersRef(courseId).doc(chapterId).update(data);
  }

  Future<void> deleteChapter(String courseId, String chapterId) async {
    final chapterRef = _chaptersRef(courseId).doc(chapterId);
    final lessonsSnap = await chapterRef.collection('lessons').get();
    
    final batch = _db.batch();
    final storageFutures = <Future>[];
    
    // Delete all lessons in the chapter and their storage files
    for (var doc in lessonsSnap.docs) {
      final lessonMap = doc.data();
      final thumbnailUrl = lessonMap['thumbnailUrl'] as String?;
      final pdfs = List<String>.from(lessonMap['pdfAttachments'] ?? []);
      
      if (thumbnailUrl != null && thumbnailUrl.contains('firebasestorage.googleapis.com')) {
        storageFutures.add(FirebaseStorage.instance.refFromURL(thumbnailUrl).delete().catchError((_) {}));
      }
      for (final pdf in pdfs) {
        if (pdf.contains('firebasestorage.googleapis.com')) {
          storageFutures.add(FirebaseStorage.instance.refFromURL(pdf).delete().catchError((_) {}));
        }
      }
      batch.delete(doc.reference);
    }
    
    // Wait for storage deletes
    if (storageFutures.isNotEmpty) {
      await Future.wait(storageFutures);
    }
    
    // Delete the chapter itself
    batch.delete(chapterRef);
    
    // Decrement the course lesson count
    if (lessonsSnap.docs.isNotEmpty) {
      final courseRef = _db.collection('courses').doc(courseId);
      batch.update(courseRef, {
        'lessonCount': FieldValue.increment(-lessonsSnap.docs.length),
      });
    }
    
    await batch.commit();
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
    final courseDoc = _db.collection('courses').doc(courseId);
    final doc = _chaptersRef(courseId).doc(chapterId);
    final lessonRef = doc.collection('lessons').doc(lesson.id);
    
    final batch = _db.batch();
    batch.set(lessonRef, lesson.toMap());
    batch.update(doc, {
      'updatedAt': FieldValue.serverTimestamp(),
      'lessonCount': FieldValue.increment(1),
    });
    batch.update(courseDoc, {
      'lessonCount': FieldValue.increment(1),
    });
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
    final courseDoc = _db.collection('courses').doc(courseId);
    final doc = _chaptersRef(courseId).doc(chapterId);
    final lessonRef = doc.collection('lessons').doc(lessonId);
    
    // Get lesson data to delete storage files
    final lessonSnap = await lessonRef.get();
    if (lessonSnap.exists && lessonSnap.data() != null) {
      final lessonMap = lessonSnap.data()!;
      final thumbnailUrl = lessonMap['thumbnailUrl'] as String?;
      final pdfs = List<String>.from(lessonMap['pdfAttachments'] ?? []);
      
      final futures = <Future>[];
      if (thumbnailUrl != null && thumbnailUrl.contains('firebasestorage.googleapis.com')) {
        futures.add(FirebaseStorage.instance.refFromURL(thumbnailUrl).delete().catchError((_) {}));
      }
      for (final pdf in pdfs) {
        if (pdf.contains('firebasestorage.googleapis.com')) {
          futures.add(FirebaseStorage.instance.refFromURL(pdf).delete().catchError((_) {}));
        }
      }
      await Future.wait(futures);
    }
    
    final batch = _db.batch();
    batch.delete(lessonRef);
    batch.update(doc, {
      'updatedAt': FieldValue.serverTimestamp(),
      'lessonCount': FieldValue.increment(-1),
    });
    batch.update(courseDoc, {
      'lessonCount': FieldValue.increment(-1),
    });
    await batch.commit();
  }

  Future<String> uploadFile(String folder, String name, Uint8List bytes, String extension, String contentType) async {
    final ref = FirebaseStorage.instance.ref('$folder/${DateTime.now().millisecondsSinceEpoch}_$name.$extension');
    await ref.putData(bytes, SettableMetadata(contentType: contentType));
    return await ref.getDownloadURL();
  }
}

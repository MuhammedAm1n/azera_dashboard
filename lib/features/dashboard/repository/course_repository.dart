import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../../core/models/course_model.dart';

class CourseRepository {
  CourseRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('courses');

  Stream<List<CourseModel>> watchAll() => _col
      .orderBy('title')
      .snapshots()
      .map((s) => s.docs.map(CourseModel.fromDoc).toList());

  Future<void> add(CourseModel course) async {
    final ref = _col.doc();
    final batch = _db.batch();
    
    batch.set(ref, {
      ...course.toMap(),
      'id': ref.id,
      'createdAt': FieldValue.serverTimestamp(),
    });

    if (course.universityId.isNotEmpty) {
      final uniRef = _db.collection('universities').doc(course.universityId);
      batch.update(uniRef, {'courseCount': FieldValue.increment(1)});
    }
    
    await batch.commit();
  }

  Future<void> update(String id, Map<String, dynamic> data) async {
    if (data.containsKey('universityId')) {
      final oldCourse = await _col.doc(id).get();
      final oldUniId = oldCourse.data()?['universityId'] as String?;
      final newUniId = data['universityId'] as String;
      
      final batch = _db.batch();
      batch.update(_col.doc(id), data);
      
      if (oldUniId != null && oldUniId != newUniId && oldUniId.isNotEmpty) {
        batch.update(_db.collection('universities').doc(oldUniId), {'courseCount': FieldValue.increment(-1)});
      }
      if (newUniId != oldUniId && newUniId.isNotEmpty) {
        batch.update(_db.collection('universities').doc(newUniId), {'courseCount': FieldValue.increment(1)});
      }
      await batch.commit();
    } else {
      await _col.doc(id).update(data);
    }
  }

  Future<void> delete(String id) async {
    final oldCourse = await _col.doc(id).get();
    final data = oldCourse.data();
    if (data == null) return;
    
    final uniId = data['universityId'] as String?;
    final thumbnailUrl = data['thumbnailUrl'] as String?;
    
    // Clean up all chapters and their lessons
    final chaptersSnap = await _col.doc(id).collection('chapters').get();
    
    // Instead of a single batch which might exceed 500 limits, we'll do batch chunking or individual deletes.
    // For admin dashboards, individual parallel deletes are usually acceptable and avoid the 500 limit.
    final futures = <Future>[];
    
    for (var chapterDoc in chaptersSnap.docs) {
      final lessonsSnap = await chapterDoc.reference.collection('lessons').get();
      for (var lessonDoc in lessonsSnap.docs) {
        futures.add(lessonDoc.reference.delete());
      }
      futures.add(chapterDoc.reference.delete());
    }
    
    // Wait for all subcollections to be deleted
    await Future.wait(futures);
    
    // Now delete the course itself and update university count atomically
    final batch = _db.batch();
    batch.delete(_col.doc(id));
    
    if (uniId != null && uniId.isNotEmpty) {
      batch.update(_db.collection('universities').doc(uniId), {'courseCount': FieldValue.increment(-1)});
    }
    await batch.commit();

    // Clean up course thumbnail from Storage if it's a Firebase Storage URL
    if (thumbnailUrl != null && thumbnailUrl.contains('firebasestorage.googleapis.com')) {
      try {
        await FirebaseStorage.instance.refFromURL(thumbnailUrl).delete();
      } catch (_) {
        // Ignore if file doesn't exist or permission denied
      }
    }
  }

  Future<String> uploadImage(String folder, String name, Uint8List bytes) async {
    final ref = FirebaseStorage.instance.ref('$folder/${DateTime.now().millisecondsSinceEpoch}_$name.jpg');
    await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
    return await ref.getDownloadURL();
  }
}

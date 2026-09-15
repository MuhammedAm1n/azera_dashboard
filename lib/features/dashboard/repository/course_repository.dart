import 'dart:async';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../../core/models/course_model.dart';

class CourseRepository {
  CourseRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('courses');
  CollectionReference<Map<String, dynamic>> get _requests =>
      _db.collection('requests');

  /// Live student count = approved requests per course (source of truth).
  /// Also heals drifted `enrolledCount` on course docs.
  Stream<List<CourseModel>> watchAll() {
    QuerySnapshot<Map<String, dynamic>>? coursesSnap;
    QuerySnapshot<Map<String, dynamic>>? approvedSnap;

    late final StreamController<List<CourseModel>> controller;
    StreamSubscription? coursesSub;
    StreamSubscription? approvedSub;
    var syncing = false;

    Future<void> emitMerged() async {
      if (coursesSnap == null || approvedSnap == null) return;
      if (controller.isClosed) return;

      final counts = <String, int>{};
      for (final doc in approvedSnap!.docs) {
        final courseId = doc.data()['courseId'] as String? ?? '';
        if (courseId.isEmpty) continue;
        counts[courseId] = (counts[courseId] ?? 0) + 1;
      }

      final courses = coursesSnap!.docs.map((doc) {
        final course = CourseModel.fromDoc(doc);
        return course.copyWith(enrolledCount: counts[course.id] ?? 0);
      }).toList();

      controller.add(courses);

      if (syncing) return;
      final drifted = <({String id, int count})>[];
      for (final doc in coursesSnap!.docs) {
        final stored = (doc.data()['enrolledCount'] as num?)?.toInt() ?? 0;
        final live = counts[doc.id] ?? 0;
        if (stored != live) drifted.add((id: doc.id, count: live));
      }
      if (drifted.isEmpty) return;

      syncing = true;
      try {
        final batch = _db.batch();
        for (final item in drifted) {
          batch.update(_col.doc(item.id), {'enrolledCount': item.count});
        }
        await batch.commit();
      } catch (_) {
        // Display already uses live counts; healing is best-effort.
      } finally {
        syncing = false;
      }
    }

    controller = StreamController<List<CourseModel>>(
      onListen: () {
        coursesSub = _col.orderBy('title').snapshots().listen(
          (snap) {
            coursesSnap = snap;
            emitMerged();
          },
          onError: controller.addError,
        );
        approvedSub = _requests
            .where('status', isEqualTo: 'approved')
            .snapshots()
            .listen(
          (snap) {
            approvedSnap = snap;
            emitMerged();
          },
          onError: controller.addError,
        );
      },
      onCancel: () {
        coursesSub?.cancel();
        approvedSub?.cancel();
      },
    );

    return controller.stream;
  }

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

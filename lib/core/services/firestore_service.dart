import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:typed_data';

import '../models/university_model.dart';
import '../models/course_model.dart';
import '../models/user_model.dart';
import '../models/request_model.dart';

/// Central Firestore service for the AzEra Admin Dashboard.
/// All writes mirror the schema used by the mobile app (az_era).
class FirestoreService {
  FirestoreService._();
  static final FirestoreService instance = FirestoreService._();

  final _db = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;

  /// Exposed so screens can generate doc IDs (e.g. universities.doc())
  FirebaseFirestore get db => _db;

  // ── Collection references ─────────────────────────────────────────────────

  CollectionReference<Map<String, dynamic>> get _universities =>
      _db.collection('universities');

  CollectionReference<Map<String, dynamic>> get _courses =>
      _db.collection('courses');

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  CollectionReference<Map<String, dynamic>> get _requests =>
      _db.collection('requests');

  // ── Universities ─────────────────────────────────────────────────────────

  Stream<List<UniversityModel>> watchUniversities() => _universities
      .orderBy('name')
      .snapshots()
      .map((s) => s.docs.map(UniversityModel.fromDoc).toList());

  Future<void> addUniversity(UniversityModel u) =>
      _universities.doc(u.id.isNotEmpty ? u.id : null).set(u.toMap());

  Future<void> updateUniversity(String id, Map<String, dynamic> data) =>
      _universities.doc(id).update(data);

  Future<void> deleteUniversity(String id) => _universities.doc(id).delete();

  // ── Courses ───────────────────────────────────────────────────────────────

  Stream<List<CourseModel>> watchCourses() => _courses
      .orderBy('title')
      .snapshots()
      .map((s) => s.docs.map(CourseModel.fromDoc).toList());

  Future<DocumentReference> addCourse(CourseModel c) {
    final data = c.toMap()..['createdAt'] = FieldValue.serverTimestamp();
    return _courses.add(data);
  }

  Future<void> updateCourse(String id, Map<String, dynamic> data) =>
      _courses.doc(id).update(data);

  Future<void> deleteCourse(String id) => _courses.doc(id).delete();

  // ── Users (Students) ──────────────────────────────────────────────────────

  Stream<List<UserModel>> watchUsers() => _users
      .orderBy('name')
      .snapshots()
      .map((s) => s.docs.map(UserModel.fromDoc).toList());

  Future<void> setUserDisabled(String uid, bool isDisabled) =>
      _users.doc(uid).update({'isDisabled': isDisabled});

  // ── Requests ──────────────────────────────────────────────────────────────

  Stream<List<RequestModel>> watchRequests() => _requests
      .orderBy('submittedAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(RequestModel.fromDoc).toList());

  Future<void> updateRequestStatus(String id, RequestStatus status) async {
    final reqDoc = await _requests.doc(id).get();
    if (!reqDoc.exists) return;

    final data = reqDoc.data()!;
    final oldStatus = data['status'] as String?;
    final courseId = data['courseId'] as String?;

    final batch = _db.batch();
    batch.update(_requests.doc(id), {'status': status.name});

    if (courseId != null && courseId.isNotEmpty) {
      if (status.name == 'approved' && oldStatus != 'approved') {
        batch.update(_courses.doc(courseId), {
          'enrolledCount': FieldValue.increment(1),
        });
      } else if (oldStatus == 'approved' && status.name != 'approved') {
        batch.update(_courses.doc(courseId), {
          'enrolledCount': FieldValue.increment(-1),
        });
      }
    }

    await batch.commit();
  }

  // ── Dashboard stats ───────────────────────────────────────────────────────

  Stream<Map<String, int>> watchDashboardStats() {
    // Listen to all four collections and combine counts in real-time.
    return Stream.fromFuture(Future.wait([
      _universities.count().get(),
      _courses.count().get(),
      _users.count().get(),
      _requests.where('status', isEqualTo: 'pending').count().get(),
    ])).asyncExpand((_) {
      return _db
          .collection('universities')
          .snapshots()
          .asyncMap((_) async {
        final results = await Future.wait([
          _universities.count().get(),
          _courses.count().get(),
          _users.count().get(),
          _requests.where('status', isEqualTo: 'pending').count().get(),
        ]);
        return {
          'universities': results[0].count ?? 0,
          'courses': results[1].count ?? 0,
          'students': results[2].count ?? 0,
          'pendingRequests': results[3].count ?? 0,
        };
      });
    });
  }

  // ── Storage upload ────────────────────────────────────────────────────────

  Future<String> uploadFile(
    Uint8List bytes,
    String path, {
    String contentType = 'image/jpeg',
  }) async {
    final ref = _storage.ref(path);
    await ref.putData(bytes, SettableMetadata(contentType: contentType));
    return await ref.getDownloadURL();
  }
}

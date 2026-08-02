import 'package:cloud_firestore/cloud_firestore.dart';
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
    await ref.set({
      ...course.toMap(),
      'id': ref.id,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> update(String id, Map<String, dynamic> data) =>
      _col.doc(id).update(data);

  Future<void> delete(String id) => _col.doc(id).delete();
}

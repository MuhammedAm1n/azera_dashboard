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
    await ref.set({
      ...course.toMap(),
      'id': ref.id,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> update(String id, Map<String, dynamic> data) =>
      _col.doc(id).update(data);

  Future<void> delete(String id) => _col.doc(id).delete();

  Future<String> uploadImage(String folder, String name, Uint8List bytes) async {
    final ref = FirebaseStorage.instance.ref('$folder/${DateTime.now().millisecondsSinceEpoch}_$name.jpg');
    await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
    return await ref.getDownloadURL();
  }
}

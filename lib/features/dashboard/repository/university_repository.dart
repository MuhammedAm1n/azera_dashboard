import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/models/university_model.dart';

class UniversityRepository {
  UniversityRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('universities');

  Stream<List<UniversityModel>> watchAll() => _col
      .orderBy('name')
      .snapshots()
      .map((s) => s.docs.map(UniversityModel.fromDoc).toList());

  Future<void> add(UniversityModel u) async {
    final ref = _col.doc();
    await ref.set({...u.toMap(), 'id': ref.id});
  }

  Future<void> update(String id, Map<String, dynamic> data) =>
      _col.doc(id).update(data);

  Future<void> delete(String id) => _col.doc(id).delete();
}

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/models/user_model.dart';

class StudentRepository {
  StudentRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('users');

  Stream<List<UserModel>> watchAll() => _col
      .orderBy('name')
      .snapshots()
      .map((s) => s.docs.map(UserModel.fromDoc).toList());

  Future<void> setDisabled(String uid, bool isDisabled) =>
      _col.doc(uid).update({'isDisabled': isDisabled});
}

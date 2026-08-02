import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/models/request_model.dart';

class RequestRepository {
  RequestRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('requests');

  Stream<List<RequestModel>> watchAll() => _col
      .orderBy('submittedAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(RequestModel.fromDoc).toList());

  Future<void> updateStatus(String id, RequestStatus status) =>
      _col.doc(id).update({'status': status.name});
}

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/models/request_model.dart';

class RequestRepository {
  RequestRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('requests');

  Stream<List<RequestModel>> watchAll() async* {
    await for (final snap in _col.orderBy('submittedAt', descending: true).snapshots()) {
      final requests = await Future.wait(snap.docs.map((doc) async {
        final data = doc.data();
        final userId = data['userId'] ?? data['studentId'] ?? '';
        
        String studentName = data['studentName'] ?? data['name'] ?? 'غير معروف';
        String? studentAvatarUrl = data['studentAvatarUrl'] ?? data['avatarUrl'];
        String? studentPhone = data['studentPhone'] ?? data['phone'];
        String universityName = data['universityName'] ?? '';
        
        if (userId.toString().isNotEmpty && data['studentName'] == null && data['name'] == null) {
          try {
            final userDoc = await _db.collection('users').doc(userId.toString()).get();
            if (userDoc.exists && userDoc.data() != null) {
              final userMap = userDoc.data()!;
              studentName = userMap['name'] ?? studentName;
              studentAvatarUrl = userMap['avatarUrl'] ?? studentAvatarUrl;
              studentPhone = userMap['phone'] ?? studentPhone;
              universityName = userMap['universityName'] ?? universityName;
            }
          } catch (_) {}
        }
        
        final finalData = Map<String, dynamic>.from(data)
          ..['studentName'] = studentName
          ..['studentAvatarUrl'] = studentAvatarUrl
          ..['studentPhone'] = studentPhone
          ..['universityName'] = universityName;
          
        return RequestModel.fromMap(finalData, doc.id);
      }));
      yield requests;
    }
  }

  Future<void> updateStatus(String id, RequestStatus status) =>
      _col.doc(id).update({'status': status.name});

  Future<void> updatePaymentStatus(String id, bool isPaid) =>
      _col.doc(id).update({'isPaid': isPaid});
}

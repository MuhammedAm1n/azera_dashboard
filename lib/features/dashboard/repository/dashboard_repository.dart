import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/models/request_model.dart';

class DashboardRepository {
  DashboardRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  /// Stream of recent requests for the dashboard panel.
  Stream<List<RequestModel>> watchRecentRequests({int limit = 5}) =>
      _db
          .collection('requests')
          .orderBy('submittedAt', descending: true)
          .limit(limit)
          .snapshots()
          .map((s) => s.docs.map(RequestModel.fromDoc).toList());

  /// Stream of realtime stats: {universities, courses, students, pendingRequests}.
  Stream<Map<String, int>> watchStats() =>
      _db.collection('requests').snapshots().asyncMap((_) async {
        final results = await Future.wait([
          _db.collection('universities').count().get(),
          _db.collection('courses').count().get(),
          _db.collection('users').count().get(),
          _db.collection('requests').where('status', isEqualTo: 'pending').count().get(),
        ]);
        return {
          'universities': results[0].count ?? 0,
          'courses': results[1].count ?? 0,
          'students': results[2].count ?? 0,
          'pendingRequests': results[3].count ?? 0,
        };
      });
}

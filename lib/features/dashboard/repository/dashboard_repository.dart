import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/models/request_model.dart';

class DashboardRepository {
  DashboardRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  /// Stream of recent requests for the dashboard panel.
  Stream<List<RequestModel>> watchRecentRequests({int limit = 5}) async* {
    await for (final snap
        in _db
            .collection('requests')
            .orderBy('submittedAt', descending: true)
            .limit(limit)
            .snapshots()) {
      final requests = await Future.wait(
        snap.docs.map((doc) async {
          final data = doc.data();
          final userId = data['userId'] ?? data['studentId'] ?? '';

          String studentName =
              data['studentName'] ?? data['name'] ?? 'غير معروف';
          String? studentAvatarUrl =
              data['studentAvatarUrl'] ?? data['avatarUrl'];
          String? studentPhone = data['studentPhone'] ?? data['phone'];
          String universityName = data['universityName'] ?? '';

          if (userId.toString().isNotEmpty &&
              data['studentName'] == null &&
              data['name'] == null) {
            try {
              final userDoc = await _db
                  .collection('users')
                  .doc(userId.toString())
                  .get();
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
        }),
      );
      yield requests;
    }
  }

  /// Stream of realtime stats: {universities, courses, students, pendingRequests}.
  Stream<Map<String, int>> watchStats() =>
      _db.collection('requests').snapshots().asyncMap((_) async {
        final results = await Future.wait([
          _db.collection('universities').count().get(),
          _db.collection('courses').count().get(),
          _db.collection('users').count().get(),
          _db
              .collection('requests')
              .where('status', isEqualTo: 'pending')
              .count()
              .get(),
        ]);
        return {
          'universities': results[0].count ?? 0,
          'courses': results[1].count ?? 0,
          'students': results[2].count ?? 0,
          'pendingRequests': results[3].count ?? 0,
        };
      });
}

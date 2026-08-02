import 'package:cloud_firestore/cloud_firestore.dart';

enum RequestStatus { pending, approved, rejected }

extension RequestStatusX on RequestStatus {
  String get label {
    switch (this) {
      case RequestStatus.pending:
        return 'قيد الانتظار';
      case RequestStatus.approved:
        return 'مقبول';
      case RequestStatus.rejected:
        return 'مرفوض';
    }
  }
}

class RequestModel {
  final String id;
  final String courseId;
  final String courseTitle;
  final String? courseThumbnailUrl;
  final String userId;
  final String studentName;
  final String? studentAvatarUrl;
  final String? studentPhone;
  final String universityName;
  final String? notes;
  final RequestStatus status;
  final DateTime submittedAt;
  final bool isPaid;

  const RequestModel({
    required this.id,
    required this.courseId,
    required this.courseTitle,
    this.courseThumbnailUrl,
    required this.userId,
    required this.studentName,
    this.studentAvatarUrl,
    this.studentPhone,
    required this.universityName,
    this.notes,
    required this.status,
    required this.submittedAt,
    this.isPaid = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'courseId': courseId,
        'courseTitle': courseTitle,
        'courseThumbnailUrl': courseThumbnailUrl,
        'userId': userId,
        'studentName': studentName,
        'studentAvatarUrl': studentAvatarUrl,
        'studentPhone': studentPhone,
        'universityName': universityName,
        'notes': notes,
        'status': status.name,
        'submittedAt': submittedAt.toIso8601String(),
        'isPaid': isPaid,
      };

  factory RequestModel.fromDoc(DocumentSnapshot doc) {
    final map = doc.data() as Map<String, dynamic>;
    return RequestModel.fromMap(map, doc.id);
  }

  factory RequestModel.fromMap(Map<String, dynamic> map, String id) {
    return RequestModel(
      id: id,
      courseId: map['courseId'] ?? '',
      courseTitle: map['courseTitle'] ?? '',
      courseThumbnailUrl: map['courseThumbnailUrl'],
      userId: map['userId'] ?? map['studentId'] ?? '',
      studentName: map['studentName'] ?? map['name'] ?? 'غير معروف',
      studentAvatarUrl: map['studentAvatarUrl'] ?? map['avatarUrl'],
      studentPhone: map['studentPhone'] ?? map['phone'],
      universityName: map['universityName'] ?? '',
      notes: map['notes'],
      status: RequestStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => RequestStatus.pending,
      ),
      submittedAt: map['submittedAt'] != null
          ? (map['submittedAt'] is Timestamp
              ? (map['submittedAt'] as Timestamp).toDate()
              : DateTime.tryParse(map['submittedAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
      isPaid: map['isPaid'] ?? false,
    );
  }

  RequestModel copyWith({RequestStatus? status, bool? isPaid}) => RequestModel(
        id: id,
        courseId: courseId,
        courseTitle: courseTitle,
        courseThumbnailUrl: courseThumbnailUrl,
        userId: userId,
        studentName: studentName,
        studentAvatarUrl: studentAvatarUrl,
        studentPhone: studentPhone,
        universityName: universityName,
        notes: notes,
        status: status ?? this.status,
        submittedAt: submittedAt,
        isPaid: isPaid ?? this.isPaid,
      );
}

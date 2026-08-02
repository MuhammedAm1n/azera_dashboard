import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class LessonModel extends Equatable {
  final String id;
  final String chapterId;
  final String title;
  final String type; // 'video', 'quiz', 'pdf'
  final String duration;
  final bool isLocked;
  final String? videoUrl;
  final String? thumbnailUrl;
  final List<String> pdfAttachments;
  final String? quizId;
  final int order;

  const LessonModel({
    required this.id,
    this.chapterId = '',
    required this.title,
    required this.type,
    this.duration = '',
    this.isLocked = true,
    this.videoUrl,
    this.thumbnailUrl,
    this.pdfAttachments = const [],
    this.quizId,
    this.order = 0,
  });

  factory LessonModel.fromMap(Map<String, dynamic> map, String id) {
    return LessonModel(
      id: id,
      chapterId: map['chapterId'] ?? '',
      title: map['title'] ?? '',
      type: map['type'] ?? 'video',
      duration: map['duration'] ?? '',
      isLocked: map['isLocked'] ?? true,
      videoUrl: map['videoUrl'],
      thumbnailUrl: map['thumbnailUrl'],
      pdfAttachments: List<String>.from(map['pdfAttachments'] ?? []),
      quizId: map['quizId'],
      order: map['order'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'chapterId': chapterId,
      'title': title,
      'type': type,
      'duration': duration,
      'isLocked': isLocked,
      'videoUrl': videoUrl,
      'thumbnailUrl': thumbnailUrl,
      'pdfAttachments': pdfAttachments,
      'quizId': quizId,
      'order': order,
    };
  }

  LessonModel copyWith({
    String? id,
    String? chapterId,
    String? title,
    String? type,
    String? duration,
    bool? isLocked,
    String? videoUrl,
    String? thumbnailUrl,
    List<String>? pdfAttachments,
    String? quizId,
    int? order,
  }) {
    return LessonModel(
      id: id ?? this.id,
      chapterId: chapterId ?? this.chapterId,
      title: title ?? this.title,
      type: type ?? this.type,
      duration: duration ?? this.duration,
      isLocked: isLocked ?? this.isLocked,
      videoUrl: videoUrl ?? this.videoUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      pdfAttachments: pdfAttachments ?? this.pdfAttachments,
      quizId: quizId ?? this.quizId,
      order: order ?? this.order,
    );
  }

  @override
  List<Object?> get props => [id, chapterId, title, type, duration, isLocked, videoUrl, thumbnailUrl, pdfAttachments, quizId, order];
}

class ChapterModel extends Equatable {
  final String id;
  final String title;
  final bool isLocked;
  final bool isHidden;
  final List<LessonModel> lessons;
  final int order;

  const ChapterModel({
    required this.id,
    required this.title,
    this.isLocked = false,
    this.isHidden = false,
    this.lessons = const [],
    this.order = 0,
  });

  factory ChapterModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final lessonsData = data['lessons'] as List<dynamic>? ?? [];
    return ChapterModel(
      id: doc.id,
      title: data['title'] ?? '',
      isLocked: data['isLocked'] ?? false,
      isHidden: data['isHidden'] ?? false,
      order: data['order'] ?? 0,
      lessons: lessonsData
          .map((l) => LessonModel.fromMap(Map<String, dynamic>.from(l as Map), l['id'] ?? ''))
          .toList()
        ..sort((a, b) => a.order.compareTo(b.order)),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'isLocked': isLocked,
      'isHidden': isHidden,
      'order': order,
    };
  }

  ChapterModel copyWith({
    String? id,
    String? title,
    bool? isLocked,
    bool? isHidden,
    List<LessonModel>? lessons,
    int? order,
  }) {
    return ChapterModel(
      id: id ?? this.id,
      title: title ?? this.title,
      isLocked: isLocked ?? this.isLocked,
      isHidden: isHidden ?? this.isHidden,
      lessons: lessons ?? this.lessons,
      order: order ?? this.order,
    );
  }

  @override
  List<Object?> get props => [id, title, isLocked, isHidden, lessons, order];
}

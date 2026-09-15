import 'package:cloud_firestore/cloud_firestore.dart';

class CourseModel {
  final String id;
  final String title;
  final String description;
  final String? thumbnailUrl;
  final String? logoUrl;
  final String universityId;
  final String universityName;
  final String category;
  final int lessonCount;
  final int enrolledCount;
  final bool isLocked;
  final String price;
  final String? salePrice;
  final String totalDuration;

  const CourseModel({
    required this.id,
    required this.title,
    required this.description,
    this.thumbnailUrl,
    this.logoUrl,
    required this.universityId,
    required this.universityName,
    required this.category,
    required this.lessonCount,
    required this.enrolledCount,
    required this.isLocked,
    required this.price,
    this.salePrice,
    this.totalDuration = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'thumbnailUrl': thumbnailUrl,
        'logoUrl': logoUrl,
        'universityId': universityId,
        'universityName': universityName,
        'category': category,
        'lessonCount': lessonCount,
        'enrolledCount': enrolledCount,
        'isLocked': isLocked,
        'price': price,
        'salePrice': salePrice,
        'totalDuration': totalDuration,
      };

  factory CourseModel.fromDoc(DocumentSnapshot doc) {
    final map = doc.data() as Map<String, dynamic>;
    return CourseModel(
      id: doc.id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      thumbnailUrl: map['thumbnailUrl'],
      logoUrl: map['logoUrl'],
      universityId: map['universityId'] ?? '',
      universityName: map['universityName'] ?? '',
      category: map['category'] ?? '',
      lessonCount: map['lessonCount'] ?? 0,
      enrolledCount: map['enrolledCount'] ?? 0,
      isLocked: map['isLocked'] ?? true,
      price: map['price'] ?? '',
      salePrice: map['salePrice'],
      totalDuration: map['totalDuration'] ?? '',
    );
  }

  CourseModel copyWith({
    String? title,
    String? description,
    String? thumbnailUrl,
    String? logoUrl,
    String? universityId,
    String? universityName,
    String? category,
    int? lessonCount,
    int? enrolledCount,
    bool? isLocked,
    String? price,
    String? salePrice,
    String? totalDuration,
  }) =>
      CourseModel(
        id: id,
        title: title ?? this.title,
        description: description ?? this.description,
        thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
        logoUrl: logoUrl ?? this.logoUrl,
        universityId: universityId ?? this.universityId,
        universityName: universityName ?? this.universityName,
        category: category ?? this.category,
        lessonCount: lessonCount ?? this.lessonCount,
        enrolledCount: enrolledCount ?? this.enrolledCount,
        isLocked: isLocked ?? this.isLocked,
        price: price ?? this.price,
        salePrice: salePrice ?? this.salePrice,
        totalDuration: totalDuration ?? this.totalDuration,
      );
}

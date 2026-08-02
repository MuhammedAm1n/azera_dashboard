import 'package:cloud_firestore/cloud_firestore.dart';

class UniversityModel {
  final String id;
  final String name;
  final String? logoUrl;
  final String? thumbnailUrl;
  final int courseCount;

  const UniversityModel({
    required this.id,
    required this.name,
    this.logoUrl,
    this.thumbnailUrl,
    required this.courseCount,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'logoUrl': logoUrl,
        'thumbnailUrl': thumbnailUrl,
        'courseCount': courseCount,
      };

  factory UniversityModel.fromDoc(DocumentSnapshot doc) {
    final map = doc.data() as Map<String, dynamic>;
    return UniversityModel(
      id: doc.id,
      name: map['name'] ?? '',
      logoUrl: map['logoUrl'],
      thumbnailUrl: map['thumbnailUrl'],
      courseCount: map['courseCount'] ?? 0,
    );
  }

  UniversityModel copyWith({String? name, String? logoUrl, String? thumbnailUrl, int? courseCount}) =>
      UniversityModel(
        id: id,
        name: name ?? this.name,
        logoUrl: logoUrl ?? this.logoUrl,
        thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
        courseCount: courseCount ?? this.courseCount,
      );
}

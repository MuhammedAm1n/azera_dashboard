import 'package:cloud_firestore/cloud_firestore.dart';

class UniversityModel {
  final String id;
  final String name;
  final String? logoUrl;
  final int courseCount;

  const UniversityModel({
    required this.id,
    required this.name,
    this.logoUrl,
    required this.courseCount,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'logoUrl': logoUrl,
        'courseCount': courseCount,
      };

  factory UniversityModel.fromDoc(DocumentSnapshot doc) {
    final map = doc.data() as Map<String, dynamic>;
    return UniversityModel(
      id: doc.id,
      name: map['name'] ?? '',
      logoUrl: map['logoUrl'],
      courseCount: map['courseCount'] ?? 0,
    );
  }

  UniversityModel copyWith({String? name, String? logoUrl, int? courseCount}) =>
      UniversityModel(
        id: id,
        name: name ?? this.name,
        logoUrl: logoUrl ?? this.logoUrl,
        courseCount: courseCount ?? this.courseCount,
      );
}

import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final String? avatarUrl;
  final String universityId;
  final String universityName;
  final bool isDisabled;
  final List<Map<String, dynamic>> courses;

  const UserModel({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.avatarUrl,
    required this.universityId,
    required this.universityName,
    this.isDisabled = false,
    this.courses = const [],
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'avatarUrl': avatarUrl,
        'universityId': universityId,
        'universityName': universityName,
        'isDisabled': isDisabled,
      };

  factory UserModel.fromDoc(DocumentSnapshot doc) {
    final map = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'],
      avatarUrl: map['avatarUrl'],
      universityId: map['universityId'] ?? '',
      universityName: map['universityName'] ?? '',
      isDisabled: map['isDisabled'] ?? false,
    );
  }

  UserModel copyWith({bool? isDisabled}) => UserModel(
        id: id,
        name: name,
        phone: phone,
        email: email,
        avatarUrl: avatarUrl,
        universityId: universityId,
        universityName: universityName,
        isDisabled: isDisabled ?? this.isDisabled,
        courses: courses,
      );
}

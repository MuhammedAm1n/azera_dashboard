import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class AnswerOption extends Equatable {
  final String id;
  final String label;
  final String text;

  const AnswerOption({
    required this.id,
    required this.label,
    required this.text,
  });

  factory AnswerOption.fromMap(Map<String, dynamic> map) {
    return AnswerOption(
      id: map['id'] ?? '',
      label: map['label'] ?? '',
      text: map['text'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'label': label,
      'text': text,
    };
  }

  @override
  List<Object?> get props => [id, label, text];
}

class QuestionModel extends Equatable {
  final String id;
  final String text;
  final List<AnswerOption> options;
  final String correctOptionId;
  final String? imageUrl;

  const QuestionModel({
    required this.id,
    required this.text,
    required this.options,
    required this.correctOptionId,
    this.imageUrl,
  });

  factory QuestionModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return QuestionModel.fromMap(data, doc.id);
  }

  factory QuestionModel.fromMap(Map<String, dynamic> map, String id) {
    final optionsList = map['options'] as List<dynamic>? ?? [];
    return QuestionModel(
      id: id,
      text: map['text'] ?? '',
      options: optionsList.map((o) => AnswerOption.fromMap(Map<String, dynamic>.from(o as Map))).toList(),
      correctOptionId: map['correctOptionId'] ?? '',
      imageUrl: map['imageUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'options': options.map((o) => o.toMap()).toList(),
      'correctOptionId': correctOptionId,
      'imageUrl': imageUrl,
    };
  }

  @override
  List<Object?> get props => [id, text, options, correctOptionId, imageUrl];
}

class QuizModel extends Equatable {
  final String id;
  final String title;
  final int duration;
  final int questionsCount;

  const QuizModel({
    required this.id,
    required this.title,
    required this.duration,
    required this.questionsCount,
  });

  factory QuizModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return QuizModel(
      id: doc.id,
      title: data['title'] ?? '',
      duration: data['duration'] ?? 15,
      questionsCount: data['questionsCount'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'duration': duration,
      'questionsCount': questionsCount,
    };
  }

  QuizModel copyWith({
    String? id,
    String? title,
    int? duration,
    int? questionsCount,
  }) {
    return QuizModel(
      id: id ?? this.id,
      title: title ?? this.title,
      duration: duration ?? this.duration,
      questionsCount: questionsCount ?? this.questionsCount,
    );
  }

  @override
  List<Object?> get props => [id, title, duration, questionsCount];
}

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/models/quiz_model.dart';

class QuizRepository {
  QuizRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _quizzesRef => _db.collection('quizzes');

  Stream<List<QuizModel>> watchQuizzes() {
    return _quizzesRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => QuizModel.fromDoc(doc)).toList();
    });
  }

  Future<void> addQuiz(QuizModel quiz) async {
    final ref = _quizzesRef.doc();
    await ref.set(quiz.toMap());
  }

  Future<void> updateQuiz(String id, Map<String, dynamic> data) async {
    await _quizzesRef.doc(id).update(data);
  }

  Future<void> deleteQuiz(String id) async {
    await _quizzesRef.doc(id).delete();
  }

  // Questions
  Stream<List<QuestionModel>> watchQuestions(String quizId) {
    return _quizzesRef.doc(quizId).snapshots().map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) return [];
      final data = snapshot.data()!;
      final questionsData = data['questions'] as List<dynamic>? ?? [];
      return questionsData.map((q) => QuestionModel.fromMap(Map<String, dynamic>.from(q as Map), q['id'] ?? '')).toList();
    });
  }

  Future<void> addQuestion(String quizId, QuestionModel question) async {
    final doc = _quizzesRef.doc(quizId);
    final snapshot = await doc.get();
    if (!snapshot.exists) return;
    
    final data = snapshot.data()!;
    final questionsData = data['questions'] as List<dynamic>? ?? [];
    final questions = questionsData.map((q) => QuestionModel.fromMap(Map<String, dynamic>.from(q as Map), q['id'] ?? '')).toList();
    
    final newId = question.id.isEmpty ? _quizzesRef.doc().id : question.id;
    final finalQuestion = QuestionModel(
      id: newId,
      text: question.text,
      options: question.options,
      correctOptionId: question.correctOptionId,
      imageUrl: question.imageUrl,
    );

    questions.add(finalQuestion);
    
    await doc.update({
      'questions': questions.map((q) => {'id': q.id, ...q.toMap()}).toList(),
      'questionsCount': questions.length,
    });
  }

  Future<void> updateQuestion(String quizId, String questionId, Map<String, dynamic> data) async {
    final doc = _quizzesRef.doc(quizId);
    final snapshot = await doc.get();
    if (!snapshot.exists) return;
    
    final snapData = snapshot.data()!;
    final questionsData = snapData['questions'] as List<dynamic>? ?? [];
    final questions = questionsData.map((q) => QuestionModel.fromMap(Map<String, dynamic>.from(q as Map), q['id'] ?? '')).toList();
    
    final index = questions.indexWhere((q) => q.id == questionId);
    if (index != -1) {
      // Create an updated QuestionModel
      final oldQ = questions[index];
      final updatedOptions = data['options'] != null 
          ? (data['options'] as List).map((o) => AnswerOption(id: o['id'], label: o['label'], text: o['text'])).toList()
          : oldQ.options;
          
      questions[index] = QuestionModel(
        id: oldQ.id,
        text: data['text'] ?? oldQ.text,
        imageUrl: data.containsKey('imageUrl') ? data['imageUrl'] : oldQ.imageUrl,
        options: updatedOptions,
        correctOptionId: data['correctOptionId'] ?? oldQ.correctOptionId,
      );
      
      await doc.update({
        'questions': questions.map((q) => {'id': q.id, ...q.toMap()}).toList(),
      });
    }
  }

  Future<void> deleteQuestion(String quizId, String questionId) async {
    final doc = _quizzesRef.doc(quizId);
    final snapshot = await doc.get();
    if (!snapshot.exists) return;
    
    final snapData = snapshot.data()!;
    final questionsData = snapData['questions'] as List<dynamic>? ?? [];
    final questions = questionsData.map((q) => QuestionModel.fromMap(Map<String, dynamic>.from(q as Map), q['id'] ?? '')).toList();
    
    questions.removeWhere((q) => q.id == questionId);
    
    await doc.update({
      'questions': questions.map((q) => {'id': q.id, ...q.toMap()}).toList(),
      'questionsCount': questions.length,
    });
  }
}

import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/quiz_model.dart';
import '../repository/quiz_repository.dart';
import 'package:equatable/equatable.dart';

abstract class QuizQuestionsState extends Equatable {
  const QuizQuestionsState();
  @override
  List<Object> get props => [];
}

class QuizQuestionsInitial extends QuizQuestionsState {}
class QuizQuestionsLoading extends QuizQuestionsState {}
class QuizQuestionsLoaded extends QuizQuestionsState {
  final List<QuestionModel> questions;
  const QuizQuestionsLoaded(this.questions);
  @override
  List<Object> get props => [questions];
}
class QuizQuestionsError extends QuizQuestionsState {
  final String message;
  const QuizQuestionsError(this.message);
  @override
  List<Object> get props => [message];
}
class QuizQuestionsActionInProgress extends QuizQuestionsState {
  final List<QuestionModel> questions;
  const QuizQuestionsActionInProgress(this.questions);
  @override
  List<Object> get props => [questions];
}

class QuizQuestionsCubit extends Cubit<QuizQuestionsState> {
  QuizQuestionsCubit({
    required QuizRepository repository,
    required String quizId,
  })  : _repo = repository,
        _quizId = quizId,
        super(QuizQuestionsInitial()) {
    _subscribe();
  }

  final QuizRepository _repo;
  final String _quizId;
  StreamSubscription<List<QuestionModel>>? _sub;
  List<QuestionModel> _current = [];

  void _subscribe() {
    emit(QuizQuestionsLoading());
    _sub = _repo.watchQuestions(_quizId).listen(
      (questions) {
        _current = questions;
        emit(QuizQuestionsLoaded(questions));
      },
      onError: (e) => emit(QuizQuestionsError(e.toString())),
    );
  }

  Future<void> addQuestion(QuestionModel question) async {
    emit(QuizQuestionsActionInProgress(_current));
    try {
      await _repo.addQuestion(_quizId, question);
    } catch (e) {
      emit(QuizQuestionsError(e.toString()));
    }
  }

  Future<void> updateQuestion(String questionId, Map<String, dynamic> data) async {
    emit(QuizQuestionsActionInProgress(_current));
    try {
      await _repo.updateQuestion(_quizId, questionId, data);
    } catch (e) {
      emit(QuizQuestionsError(e.toString()));
    }
  }

  Future<void> deleteQuestion(String questionId) async {
    emit(QuizQuestionsActionInProgress(_current));
    try {
      await _repo.deleteQuestion(_quizId, questionId);
    } catch (e) {
      emit(QuizQuestionsError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}

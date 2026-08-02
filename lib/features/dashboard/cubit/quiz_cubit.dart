import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/quiz_model.dart';
import '../repository/quiz_repository.dart';
import 'quiz_state.dart';

class QuizCubit extends Cubit<QuizState> {
  QuizCubit({required QuizRepository repository})
      : _repo = repository,
        super(QuizInitial()) {
    _subscribe();
  }

  final QuizRepository _repo;
  StreamSubscription<List<QuizModel>>? _sub;
  List<QuizModel> _current = [];

  void _subscribe() {
    emit(QuizLoading());
    _sub = _repo.watchQuizzes().listen(
      (quizzes) {
        _current = quizzes;
        emit(QuizLoaded(quizzes));
      },
      onError: (e) => emit(QuizError(e.toString())),
    );
  }

  Future<void> addQuiz(QuizModel quiz) async {
    emit(QuizActionInProgress(_current));
    try {
      await _repo.addQuiz(quiz);
    } catch (e) {
      emit(QuizError(e.toString()));
    }
  }

  Future<void> updateQuiz(String id, Map<String, dynamic> data) async {
    emit(QuizActionInProgress(_current));
    try {
      await _repo.updateQuiz(id, data);
    } catch (e) {
      emit(QuizError(e.toString()));
    }
  }

  Future<void> deleteQuiz(String id) async {
    emit(QuizActionInProgress(_current));
    try {
      await _repo.deleteQuiz(id);
    } catch (e) {
      emit(QuizError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}

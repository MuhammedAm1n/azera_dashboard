import 'package:equatable/equatable.dart';
import '../../../core/models/content_model.dart';

abstract class CourseContentState extends Equatable {
  const CourseContentState();
  @override
  List<Object> get props => [];
}

class CourseContentInitial extends CourseContentState {
  const CourseContentInitial();
}

class CourseContentLoading extends CourseContentState {
  const CourseContentLoading();
}

class CourseContentLoaded extends CourseContentState {
  final List<ChapterModel> chapters;
  const CourseContentLoaded(this.chapters);

  @override
  List<Object> get props => [chapters];
}

class CourseContentError extends CourseContentState {
  final String message;
  const CourseContentError(this.message);

  @override
  List<Object> get props => [message];
}

class CourseContentActionInProgress extends CourseContentState {
  final List<ChapterModel> chapters;
  const CourseContentActionInProgress(this.chapters);

  @override
  List<Object> get props => [chapters];
}

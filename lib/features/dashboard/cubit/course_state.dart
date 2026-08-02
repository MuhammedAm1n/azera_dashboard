import 'package:equatable/equatable.dart';
import '../../../core/models/course_model.dart';

abstract class CourseState extends Equatable {
  const CourseState();
  @override
  List<Object?> get props => [];
}

class CourseInitial extends CourseState {
  const CourseInitial();
}

class CourseLoading extends CourseState {
  const CourseLoading();
}

class CourseLoaded extends CourseState {
  final List<CourseModel> courses;
  const CourseLoaded(this.courses);
  @override
  List<Object?> get props => [courses];
}

class CourseError extends CourseState {
  final String message;
  const CourseError(this.message);
  @override
  List<Object?> get props => [message];
}

class CourseActionInProgress extends CourseState {
  final List<CourseModel> courses;
  const CourseActionInProgress(this.courses);
  @override
  List<Object?> get props => [courses];
}

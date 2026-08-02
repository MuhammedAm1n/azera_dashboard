import 'package:equatable/equatable.dart';
import '../../../core/models/university_model.dart';

abstract class UniversityState extends Equatable {
  const UniversityState();
  @override
  List<Object?> get props => [];
}

class UniversityInitial extends UniversityState {
  const UniversityInitial();
}

class UniversityLoading extends UniversityState {
  const UniversityLoading();
}

class UniversityLoaded extends UniversityState {
  final List<UniversityModel> universities;
  const UniversityLoaded(this.universities);
  @override
  List<Object?> get props => [universities];
}

class UniversityError extends UniversityState {
  final String message;
  const UniversityError(this.message);
  @override
  List<Object?> get props => [message];
}

class UniversityActionInProgress extends UniversityState {
  final List<UniversityModel> universities;
  const UniversityActionInProgress(this.universities);
  @override
  List<Object?> get props => [universities];
}

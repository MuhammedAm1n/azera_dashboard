import 'package:equatable/equatable.dart';
import '../../../core/models/request_model.dart';

abstract class DashboardState extends Equatable {
  const DashboardState();
  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

class DashboardLoaded extends DashboardState {
  final Map<String, int> stats;
  final List<RequestModel> recentRequests;

  const DashboardLoaded({required this.stats, required this.recentRequests});

  int get universities => stats['universities'] ?? 0;
  int get courses => stats['courses'] ?? 0;
  int get students => stats['students'] ?? 0;
  int get pendingRequests => stats['pendingRequests'] ?? 0;

  @override
  List<Object?> get props => [stats, recentRequests];
}

class DashboardError extends DashboardState {
  final String message;
  const DashboardError(this.message);
  @override
  List<Object?> get props => [message];
}

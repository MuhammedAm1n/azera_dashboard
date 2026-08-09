import 'package:equatable/equatable.dart';

abstract class WhatsappSettingsState extends Equatable {
  const WhatsappSettingsState();
  @override
  List<Object?> get props => [];
}

class WhatsappSettingsInitial extends WhatsappSettingsState {}
class WhatsappSettingsLoading extends WhatsappSettingsState {}
class WhatsappSettingsSuccess extends WhatsappSettingsState {}
class WhatsappSettingsError extends WhatsappSettingsState {
  final String message;
  const WhatsappSettingsError(this.message);
  @override
  List<Object?> get props => [message];
}

import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../repository/whatsapp_settings_repository.dart';
import 'whatsapp_settings_state.dart';

class WhatsappSettingsCubit extends Cubit<WhatsappSettingsState> {
  final WhatsappSettingsRepository _repository;
  StreamSubscription<String?>? _sub;
  String? currentNumber;

  WhatsappSettingsCubit({required WhatsappSettingsRepository repository})
      : _repository = repository,
        super(WhatsappSettingsInitial()) {
    _init();
  }

  void _init() {
    _sub = _repository.watchWhatsappNumber().listen((number) {
      currentNumber = number;
      emit(WhatsappSettingsSuccess());
    }, onError: (e) {
      emit(WhatsappSettingsError(e.toString()));
    });
  }

  Future<void> saveNumber(String number) async {
    emit(WhatsappSettingsLoading());
    try {
      await _repository.saveWhatsappNumber(number);
      emit(WhatsappSettingsSuccess());
    } catch (e) {
      emit(WhatsappSettingsError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}

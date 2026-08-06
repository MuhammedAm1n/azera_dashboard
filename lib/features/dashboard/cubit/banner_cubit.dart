import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../repository/banner_repository.dart';

part 'banner_state.dart';

class BannerCubit extends Cubit<BannerState> {
  BannerCubit({required BannerRepository repository})
      : _repo = repository,
        super(const BannerInitial()) {
    _subscribe();
  }

  final BannerRepository _repo;
  StreamSubscription<String?>? _sub;

  void _subscribe() {
    _sub = _repo.watchBannerUrl().listen(
      (url) => emit(BannerLoaded(url)),
      onError: (e) => emit(BannerError(e.toString())),
    );
  }

  Future<void> uploadBanner(Uint8List bytes, String extension) async {
    final currentUrl = state is BannerLoaded ? (state as BannerLoaded).url : null;
    emit(BannerUploading(currentUrl));
    try {
      await _repo.uploadAndSaveBanner(bytes, extension);
      // Stream subscription will emit BannerLoaded with new URL automatically.
    } catch (e) {
      emit(BannerError(e.toString()));
    }
  }

  Future<void> resetBanner() async {
    final currentUrl = state is BannerLoaded ? (state as BannerLoaded).url : null;
    emit(BannerUploading(currentUrl));
    try {
      await _repo.resetBanner();
    } catch (e) {
      emit(BannerError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}

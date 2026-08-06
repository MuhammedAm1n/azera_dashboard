part of 'banner_cubit.dart';

sealed class BannerState {
  const BannerState();
}

class BannerInitial extends BannerState {
  const BannerInitial();
}

class BannerLoaded extends BannerState {
  final String? url;
  const BannerLoaded(this.url);
}

class BannerUploading extends BannerState {
  /// The URL that was active before the upload started (shown during upload).
  final String? previousUrl;
  const BannerUploading(this.previousUrl);
}

class BannerError extends BannerState {
  final String message;
  const BannerError(this.message);
}

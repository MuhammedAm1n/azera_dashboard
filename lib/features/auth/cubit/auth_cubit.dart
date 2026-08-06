import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../repository/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({required AuthRepository repository})
    : _repo = repository,
      super(const AuthInitial());

  final AuthRepository _repo;

  Future<void> signIn(String email, String password) async {
    emit(const AuthLoading());
    try {
      await _repo.signIn(email, password);
      emit(const AuthSuccess());
    } on FirebaseAuthException catch (e) {
      if (e.code == 'channel-error') {
        emit(AuthFailure('channel-error: ${e.message}'));
      } else {
        emit(AuthFailure(_mapError(e.code)));
      }
    } catch (e) {
      emit(AuthFailure('حدث خطأ غير متوقع: $e'));
    }
  }

  Future<void> signOut() async {
    await _repo.signOut();
    emit(const AuthInitial());
  }

  String _mapError(String code) => switch (code) {
    'user-not-found' => 'لا يوجد حساب بهذا البريد الإلكتروني',
    'wrong-password' => 'كلمة المرور غير صحيحة',
    'invalid-email' => 'صيغة البريد الإلكتروني غير صحيحة',
    'user-disabled' => 'هذا الحساب معطل. تواصل مع الدعم',
    'too-many-requests' => 'محاولات كثيرة جداً. حاول لاحقاً',
    'invalid-credential' => 'بيانات الدخول غير صحيحة',
    _ => 'خطأ في تسجيل الدخول: $code',
  };
}

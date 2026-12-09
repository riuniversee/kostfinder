import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_exception.dart';

/// Kontrak layanan autentikasi Pemilik Kos.
abstract class AuthRepository {
  String? get currentUserId;
  String? get currentUserEmail;
  bool get isLoggedIn;

  Future<void> signIn({required String email, required String password});
  Future<void> signUp({required String email, required String password});
  Future<void> signOut();
}

/// Implementasi [AuthRepository] menggunakan Supabase Auth.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;
  static const Duration _timeout = Duration(seconds: 12);

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  @override
  String? get currentUserEmail => _client.auth.currentUser?.email;

  @override
  bool get isLoggedIn => _client.auth.currentUser != null;

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _client.auth
          .signInWithPassword(email: email.trim(), password: password)
          .timeout(_timeout);
    } catch (error) {
      throw _mapAuthError(error, defaultMessage: 'Gagal masuk ke akun.');
    }
  }

  @override
  Future<void> signUp({required String email, required String password}) async {
    try {
      await _client.auth
          .signUp(email: email.trim(), password: password)
          .timeout(_timeout);
    } catch (error) {
      throw _mapAuthError(error, defaultMessage: 'Gagal mendaftarkan akun.');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut().timeout(_timeout);
    } catch (error) {
      throw _mapAuthError(error, defaultMessage: 'Gagal keluar dari akun.');
    }
  }

  AppException _mapAuthError(Object error, {required String defaultMessage}) {
    if (error is AppException) return error;

    if (error is SocketException || error is TimeoutException) {
      return const AppException(
        'Koneksi internet gagal. Periksa jaringan Anda lalu coba lagi.',
      );
    }

    if (error is AuthException) {
      final msg = error.message.toLowerCase();
      if (msg.contains('invalid login credentials')) {
        return const AppException('Email atau kata sandi salah.');
      }
      if (msg.contains('user already registered')) {
        return const AppException(
          'Email sudah terdaftar. Silakan masuk dengan akun tersebut.',
        );
      }
      if (msg.contains('email not confirmed')) {
        return const AppException(
          'Email belum dikonfirmasi. Silakan periksa email Anda.',
        );
      }
      if (msg.contains('password')) {
        return const AppException(
          'Kata sandi tidak memenuhi ketentuan (minimal 6 karakter).',
        );
      }
      return AppException('$defaultMessage (${error.message})');
    }

    final text = error.toString().toLowerCase();
    if (text.contains('socket') ||
        text.contains('failed host lookup') ||
        text.contains('clientexception') ||
        text.contains('network') ||
        text.contains('connection')) {
      return const AppException(
        'Koneksi internet gagal. Periksa jaringan Anda lalu coba lagi.',
      );
    }

    return AppException(defaultMessage);
  }
}

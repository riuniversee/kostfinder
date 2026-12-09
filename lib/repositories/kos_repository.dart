import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/kos.dart';
import 'app_exception.dart';

/// Kontrak akses data kos agar mudah diuji tanpa ketergantungan jaringan.
abstract class KosRepository {
  Future<List<Kos>> fetchKosList({
    String? query,
    int? maxPrice,
    List<String> facilities = const [],
  });

  Future<Kos> fetchKosDetail(String id);

  Future<List<Kos>> fetchOwnerKosList(String ownerId);

  Future<Kos> createKos({required Kos kos, required String ownerId});

  Future<Kos> updateKos({required Kos kos});

  Future<void> deleteKos(String id);
}

/// Implementasi [KosRepository] menggunakan Supabase PostgREST.
class SupabaseKosRepository implements KosRepository {
  SupabaseKosRepository(this._client);

  final SupabaseClient _client;
  static const Duration _timeout = Duration(seconds: 12);

  @override
  Future<List<Kos>> fetchKosList({
    String? query,
    int? maxPrice,
    List<String> facilities = const [],
  }) async {
    try {
      var filterBuilder = _client.from('kos').select();

      if (maxPrice != null && maxPrice > 0) {
        filterBuilder = filterBuilder.lte('monthly_price', maxPrice);
      }

      if (facilities.isNotEmpty) {
        filterBuilder = filterBuilder.contains('facilities', facilities);
      }

      final cleanQuery = (query ?? '').trim().replaceAll(',', ' ');
      if (cleanQuery.isNotEmpty) {
        filterBuilder = filterBuilder.or(
          'name.ilike.%$cleanQuery%,area.ilike.%$cleanQuery%',
        );
      }

      final data = await filterBuilder
          .order('created_at', ascending: false)
          .timeout(_timeout);

      return (data as List<dynamic>)
          .map((row) => Kos.fromJson(Map<String, dynamic>.from(row as Map)))
          .toList();
    } catch (error) {
      throw _mapError(error, defaultMessage: 'Gagal memuat daftar kos.');
    }
  }

  @override
  Future<Kos> fetchKosDetail(String id) async {
    try {
      final row = await _client
          .from('kos')
          .select()
          .eq('id', id)
          .single()
          .timeout(_timeout);

      return Kos.fromJson(Map<String, dynamic>.from(row));
    } catch (error) {
      throw _mapError(error, defaultMessage: 'Gagal memuat detail kos.');
    }
  }

  @override
  Future<List<Kos>> fetchOwnerKosList(String ownerId) async {
    try {
      final data = await _client
          .from('kos')
          .select()
          .eq('owner_id', ownerId)
          .order('created_at', ascending: false)
          .timeout(_timeout);

      return (data as List<dynamic>)
          .map((row) => Kos.fromJson(Map<String, dynamic>.from(row as Map)))
          .toList();
    } catch (error) {
      throw _mapError(error, defaultMessage: 'Gagal memuat daftar kos Anda.');
    }
  }

  @override
  Future<Kos> createKos({required Kos kos, required String ownerId}) async {
    try {
      final row = await _client
          .from('kos')
          .insert(kos.toPayload(ownerIdOverride: ownerId))
          .select()
          .single()
          .timeout(_timeout);

      return Kos.fromJson(Map<String, dynamic>.from(row));
    } catch (error) {
      throw _mapError(error, defaultMessage: 'Gagal menyimpan data kos.');
    }
  }

  @override
  Future<Kos> updateKos({required Kos kos}) async {
    try {
      final row = await _client
          .from('kos')
          .update(kos.toPayload())
          .eq('id', kos.id)
          .select()
          .single()
          .timeout(_timeout);

      return Kos.fromJson(Map<String, dynamic>.from(row));
    } catch (error) {
      throw _mapError(error, defaultMessage: 'Gagal memperbarui data kos.');
    }
  }

  @override
  Future<void> deleteKos(String id) async {
    try {
      await _client.from('kos').delete().eq('id', id).timeout(_timeout);
    } catch (error) {
      throw _mapError(error, defaultMessage: 'Gagal menghapus data kos.');
    }
  }

  AppException _mapError(Object error, {required String defaultMessage}) {
    if (error is AppException) return error;

    if (error is SocketException || error is TimeoutException) {
      return const AppException(
        'Koneksi internet gagal atau timeout. Periksa jaringan Anda lalu coba lagi.',
      );
    }

    if (error is PostgrestException) {
      final msgLower = error.message.toLowerCase();
      if (error.code == '42501' ||
          msgLower.contains('row-level security') ||
          msgLower.contains('permission denied')) {
        return const AppException(
          'Akses ditolak. Anda tidak memiliki izin untuk mengubah data kos ini.',
        );
      }
      if (error.code == 'PGRST116') {
        return const AppException(
          'Data kos tidak ditemukan atau akses ditolak.',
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

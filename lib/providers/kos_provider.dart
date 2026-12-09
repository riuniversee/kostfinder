import 'package:flutter/foundation.dart';

import '../models/kos.dart';
import '../repositories/app_exception.dart';
import '../repositories/kos_repository.dart';

/// Mengelola state daftar kos publik, filter/pencarian, detail, dan CRUD pemilik.
class KosProvider extends ChangeNotifier {
  KosProvider(this._repository);

  final KosRepository _repository;

  // State katalog publik (US01 & US02)
  List<Kos> _items = const [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  int? _maxPrice;
  List<String> _selectedFacilities = const [];

  // State detail kos (US03)
  Kos? _selectedKos;
  bool _isDetailLoading = false;
  String? _detailErrorMessage;

  // State kos milik pemilik (US05 - US07)
  List<Kos> _ownerItems = const [];
  bool _isOwnerLoading = false;
  String? _ownerErrorMessage;
  bool _isSubmitting = false;

  List<Kos> get items => _items;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  int? get maxPrice => _maxPrice;
  List<String> get selectedFacilities => _selectedFacilities;
  bool get hasActiveFilter =>
      _searchQuery.trim().isNotEmpty ||
      (_maxPrice != null && _maxPrice! > 0) ||
      _selectedFacilities.isNotEmpty;

  Kos? get selectedKos => _selectedKos;
  bool get isDetailLoading => _isDetailLoading;
  String? get detailErrorMessage => _detailErrorMessage;

  List<Kos> get ownerItems => _ownerItems;
  bool get isOwnerLoading => _isOwnerLoading;
  String? get ownerErrorMessage => _ownerErrorMessage;
  bool get isSubmitting => _isSubmitting;

  /// Memuat daftar kos publik sesuai kata kunci dan filter aktif.
  Future<void> loadKosList() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await _repository.fetchKosList(
        query: _searchQuery,
        maxPrice: _maxPrice,
        facilities: _selectedFacilities,
      );
    } on AppException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Terjadi kesalahan saat memuat daftar kos.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Memperbarui kata kunci pencarian nama/area lalu memuat ulang daftar.
  Future<void> updateSearch(String query) async {
    _searchQuery = query;
    await loadKosList();
  }

  /// Menerapkan filter harga maksimal dan fasilitas utama lalu memuat ulang daftar.
  Future<void> applyFilters({
    int? maxPrice,
    required List<String> facilities,
  }) async {
    _maxPrice = maxPrice;
    _selectedFacilities = List<String>.unmodifiable(facilities);
    await loadKosList();
  }

  /// Menghapus seluruh pencarian dan filter aktif lalu memuat ulang daftar.
  Future<void> resetFilters() async {
    _searchQuery = '';
    _maxPrice = null;
    _selectedFacilities = const [];
    await loadKosList();
  }

  /// Memuat detail satu kos berdasarkan ID.
  Future<void> loadKosDetail(String id, {Kos? initialKos}) async {
    if (initialKos != null) {
      _selectedKos = initialKos;
    }
    _isDetailLoading = true;
    _detailErrorMessage = null;
    notifyListeners();

    try {
      _selectedKos = await _repository.fetchKosDetail(id);
    } on AppException catch (e) {
      _detailErrorMessage = e.message;
    } catch (_) {
      _detailErrorMessage = 'Terjadi kesalahan saat memuat detail kos.';
    } finally {
      _isDetailLoading = false;
      notifyListeners();
    }
  }

  /// Memuat daftar kos milik pemilik yang sedang login.
  Future<void> loadOwnerKosList(String ownerId) async {
    _isOwnerLoading = true;
    _ownerErrorMessage = null;
    notifyListeners();

    try {
      _ownerItems = await _repository.fetchOwnerKosList(ownerId);
    } on AppException catch (e) {
      _ownerErrorMessage = e.message;
    } catch (_) {
      _ownerErrorMessage = 'Terjadi kesalahan saat memuat daftar kos Anda.';
    } finally {
      _isOwnerLoading = false;
      notifyListeners();
    }
  }

  /// Menambahkan kos baru milik pemilik lalu menyegarkan daftar pemilik & publik.
  Future<String?> createKos({required Kos kos, required String ownerId}) async {
    _isSubmitting = true;
    notifyListeners();

    try {
      await _repository.createKos(kos: kos, ownerId: ownerId);
      await Future.wait([
        loadOwnerKosList(ownerId),
        loadKosList(),
      ]);
      return null;
    } on AppException catch (e) {
      return e.message;
    } catch (_) {
      return 'Terjadi kesalahan saat menyimpan data kos.';
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Memperbarui data kos milik pemilik lalu menyegarkan daftar pemilik & publik.
  Future<String?> updateKos({required Kos kos, required String ownerId}) async {
    _isSubmitting = true;
    notifyListeners();

    try {
      await _repository.updateKos(kos: kos);
      await Future.wait([
        loadOwnerKosList(ownerId),
        loadKosList(),
      ]);
      return null;
    } on AppException catch (e) {
      return e.message;
    } catch (_) {
      return 'Terjadi kesalahan saat memperbarui data kos.';
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Menghapus data kos milik pemilik lalu menyegarkan daftar pemilik & publik.
  Future<String?> deleteKos({
    required String id,
    required String ownerId,
  }) async {
    _isSubmitting = true;
    notifyListeners();

    try {
      await _repository.deleteKos(id);
      await Future.wait([
        loadOwnerKosList(ownerId),
        loadKosList(),
      ]);
      return null;
    } on AppException catch (e) {
      return e.message;
    } catch (_) {
      return 'Terjadi kesalahan saat menghapus data kos.';
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void clearOwnerItems() {
    _ownerItems = const [];
    _ownerErrorMessage = null;
    notifyListeners();
  }
}

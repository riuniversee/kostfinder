import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder_mini/main.dart';
import 'package:kosfinder_mini/models/kos.dart';
import 'package:kosfinder_mini/repositories/app_exception.dart';
import 'package:kosfinder_mini/repositories/auth_repository.dart';
import 'package:kosfinder_mini/repositories/kos_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.initialLoggedIn = false, this.failAuth = false});

  bool initialLoggedIn;
  bool failAuth;
  String? _userId;
  String? _email;

  @override
  String? get currentUserId =>
      initialLoggedIn ? (_userId ?? 'owner-1') : _userId;

  @override
  String? get currentUserEmail =>
      initialLoggedIn ? (_email ?? 'owner@kos.test') : _email;

  @override
  bool get isLoggedIn => initialLoggedIn || _userId != null;

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    if (failAuth) {
      throw const AppException('Email atau kata sandi salah.');
    }
    _userId = 'owner-1';
    _email = email;
  }

  @override
  Future<void> signUp({
    required String email,
    required String password,
  }) async {
    if (failAuth) {
      throw const AppException('Koneksi internet gagal.');
    }
    _userId = 'owner-1';
    _email = email;
  }

  @override
  Future<void> signOut() async {
    initialLoggedIn = false;
    _userId = null;
    _email = null;
  }
}

class FakeKosRepository implements KosRepository {
  FakeKosRepository({
    List<Kos>? seed,
    this.failFetchList = false,
    this.failFetchDetail = false,
    this.failMutate = false,
  }) : store = List<Kos>.from(seed ?? const []);

  final List<Kos> store;
  bool failFetchList;
  bool failFetchDetail;
  bool failMutate;

  @override
  Future<List<Kos>> fetchKosList({
    String? query,
    int? maxPrice,
    List<String> facilities = const [],
  }) async {
    if (failFetchList) {
      throw const AppException(
        'Koneksi internet gagal. Periksa jaringan Anda lalu coba lagi.',
      );
    }

    final q = (query ?? '').trim().toLowerCase();
    return store.where((kos) {
      final matchesQuery = q.isEmpty ||
          kos.name.toLowerCase().contains(q) ||
          kos.area.toLowerCase().contains(q);
      final matchesPrice =
          maxPrice == null || maxPrice <= 0 || kos.monthlyPrice <= maxPrice;
      final matchesFacilities = facilities.every(
        (f) => kos.facilities.contains(f),
      );
      return matchesQuery && matchesPrice && matchesFacilities;
    }).toList();
  }

  @override
  Future<Kos> fetchKosDetail(String id) async {
    if (failFetchDetail) {
      throw const AppException(
        'Koneksi internet gagal. Periksa jaringan Anda lalu coba lagi.',
      );
    }
    return store.firstWhere((kos) => kos.id == id);
  }

  @override
  Future<List<Kos>> fetchOwnerKosList(String ownerId) async {
    return store.where((kos) => kos.ownerId == ownerId).toList();
  }

  @override
  Future<Kos> createKos({required Kos kos, required String ownerId}) async {
    if (failMutate) {
      throw const AppException(
        'Koneksi internet gagal. Periksa jaringan Anda lalu coba lagi.',
      );
    }
    final created = kos.copyWith(
      id: 'kos-${store.length + 1}',
      ownerId: ownerId,
    );
    store.insert(0, created);
    return created;
  }

  @override
  Future<Kos> updateKos({required Kos kos}) async {
    if (failMutate) {
      throw const AppException('Akses ditolak.');
    }
    final index = store.indexWhere((item) => item.id == kos.id);
    if (index != -1) {
      store[index] = kos;
    }
    return kos;
  }

  @override
  Future<void> deleteKos(String id) async {
    if (failMutate) {
      throw const AppException('Akses ditolak.');
    }
    store.removeWhere((item) => item.id == id);
  }
}

List<Kos> _sampleData() => const [
      Kos(
        id: '1',
        ownerId: 'owner-1',
        name: 'Kos Melati',
        area: 'Singaraja',
        monthlyPrice: 750000,
        facilities: ['WiFi', 'AC'],
        isAvailable: true,
        description: 'Dekat kampus Undiksha.',
      ),
      Kos(
        id: '2',
        ownerId: 'owner-2',
        name: 'Kos Kenanga',
        area: 'Sukasada',
        monthlyPrice: 600000,
        facilities: ['WiFi', 'Parkir'],
        isAvailable: false,
        description: 'Lingkungan tenang.',
      ),
    ];

void main() {
  testWidgets('US01 & US02: beranda publik, pencarian, filter, dan reset',
      (tester) async {
    final kosRepo = FakeKosRepository(seed: _sampleData());
    final authRepo = FakeAuthRepository();

    await tester.pumpWidget(
      KosFinderApp(authRepository: authRepo, kosRepository: kosRepo),
    );
    await tester.pumpAndSettle();

    // US01-AC1: daftar kos tampil tanpa login
    expect(find.text('Kos Melati'), findsOneWidget);
    expect(find.text('Kos Kenanga'), findsOneWidget);
    expect(find.text('Singaraja • Rp750.000/bulan'), findsOneWidget);

    // US02-AC1: cari berdasarkan area
    await tester.enterText(find.byType(TextField), 'sukasada');
    await tester.pumpAndSettle();
    expect(find.text('Kos Kenanga'), findsOneWidget);
    expect(find.text('Kos Melati'), findsNothing);

    // US02-AC2: pencarian kosong + Reset Filter
    await tester.enterText(find.byType(TextField), 'tidakada');
    await tester.pumpAndSettle();
    expect(
      find.text('Tidak ada kos yang cocok dengan pencarian/filter.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Reset Filter'));
    await tester.pumpAndSettle();
    expect(find.text('Kos Melati'), findsOneWidget);
    expect(find.text('Kos Kenanga'), findsOneWidget);
  });

  testWidgets('US01-AC2 & AC3: data kosong dan kondisi luring + coba lagi',
      (tester) async {
    final kosRepo = FakeKosRepository(seed: const [], failFetchList: true);
    final authRepo = FakeAuthRepository();

    await tester.pumpWidget(
      KosFinderApp(authRepository: authRepo, kosRepository: kosRepo),
    );
    await tester.pumpAndSettle();

    // US01-AC3: gagal koneksi tanpa crash + tombol Coba Lagi
    expect(find.text('Coba Lagi'), findsOneWidget);

    // Pulihkan jaringan dan coba lagi -> US01-AC2 data kosong
    kosRepo.failFetchList = false;
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada kos tersedia'), findsOneWidget);
  });

  testWidgets('US03 & About: buka detail kos (luring & normal) dan AboutScreen',
      (tester) async {
    final kosRepo = FakeKosRepository(
      seed: _sampleData(),
      failFetchDetail: true,
    );
    final authRepo = FakeAuthRepository();

    await tester.pumpWidget(
      KosFinderApp(authRepository: authRepo, kosRepository: kosRepo),
    );
    await tester.pumpAndSettle();

    // Buka detail saat luring (US03-AC2)
    await tester.tap(find.text('Kos Melati'));
    await tester.pumpAndSettle();
    expect(find.text('Coba Lagi'), findsOneWidget);

    // Pulihkan lalu coba lagi (US03-AC1)
    kosRepo.failFetchDetail = false;
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Dekat kampus Undiksha.'), findsOneWidget);
    expect(find.text('AC'), findsOneWidget);

    // Kembali ke beranda lalu buka AboutScreen
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tentang Aplikasi'));
    await tester.pumpAndSettle();
    expect(find.text('2455011013 - Marvello Adwitya Nyahu'), findsOneWidget);
  });

  testWidgets('US04-US07: login pemilik, tambah (gagal jaga input & sukses), edit, hapus',
      (tester) async {
    final kosRepo = FakeKosRepository(seed: _sampleData());
    final authRepo = FakeAuthRepository();

    await tester.pumpWidget(
      KosFinderApp(authRepository: authRepo, kosRepository: kosRepo),
    );
    await tester.pumpAndSettle();

    // Masuk ke menu Pemilik Kos -> AuthScreen (US04)
    await tester.tap(find.text('Pemilik Kos'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'pemilik@kos.id',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Kata Sandi'),
      'rahasia123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    // Tampil hanya kos milik owner-1 (Kos Melati)
    expect(find.text('Kelola Kos Saya'), findsOneWidget);
    expect(find.text('Kos Melati'), findsOneWidget);
    expect(find.text('Kos Kenanga'), findsNothing);

    // Buka form Tambah Kos -> uji gagal simpan menjaga input (US05-AC2)
    kosRepo.failMutate = true;
    await tester.tap(find.text('Tambah Kos'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama Kos *'),
      'Kos Dahlia',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Area / Wilayah *'),
      'Buleleng',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Harga per Bulan (Rp) *'),
      '900000',
    );
    final saveButton = find.widgetWithText(FilledButton, 'Simpan');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    // Masih di form, pesan galat tampil, dan nilai input tetap utuh
    expect(find.text('Tambah Kos Baru'), findsOneWidget);
    expect(find.text('Kos Dahlia'), findsOneWidget);

    // Pulihkan lalu simpan berhasil (US05-AC1)
    kosRepo.failMutate = false;
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    expect(find.text('Kos Dahlia'), findsOneWidget);

    // Ubah Kos Dahlia menjadi Kos Dahlia Baru (US06-AC1)
    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama Kos *'),
      'Kos Dahlia Baru',
    );
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    expect(find.text('Kos Dahlia Baru'), findsOneWidget);

    // Hapus Kos Dahlia Baru dengan konfirmasi (US07-AC1)
    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Kos Dahlia Baru'), findsNothing);
  });
}

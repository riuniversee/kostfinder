import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder_mini/config/app_config.dart';
import 'package:kosfinder_mini/models/kos.dart';
import 'package:kosfinder_mini/utils/formatters.dart';

void main() {
  group('AppConfig.fromMap', () {
    test('berhasil memuat SUPABASE_URL dan SUPABASE_ANON_KEY yang valid', () {
      final config = AppConfig.fromMap({
        'SUPABASE_URL': 'https://demo.supabase.co',
        'SUPABASE_ANON_KEY': 'anon-key-123',
      });

      expect(config.supabaseUrl, 'https://demo.supabase.co');
      expect(config.supabaseAnonKey, 'anon-key-123');
    });

    test('gagal cepat bila variabel kosong atau tidak ada', () {
      expect(
        () => AppConfig.fromMap({'SUPABASE_URL': '', 'SUPABASE_ANON_KEY': ''}),
        throwsA(isA<AppConfigException>()),
      );
    });

    test('gagal cepat bila SUPABASE_URL bukan http/https', () {
      expect(
        () => AppConfig.fromMap({
          'SUPABASE_URL': 'invalid-url',
          'SUPABASE_ANON_KEY': 'anon-key-123',
        }),
        throwsA(isA<AppConfigException>()),
      );
    });
  });

  group('Kos model & formatRupiah', () {
    test('fromJson dan toPayload memetakan kolom public.kos dengan benar', () {
      final kos = Kos.fromJson({
        'id': 'kos-1',
        'owner_id': 'owner-1',
        'name': 'Kos Melati',
        'area': 'Singaraja',
        'monthly_price': 750000,
        'facilities': ['WiFi', 'AC'],
        'is_available': true,
        'description': 'Dekat kampus',
      });

      expect(kos.id, 'kos-1');
      expect(kos.ownerId, 'owner-1');
      expect(kos.name, 'Kos Melati');
      expect(kos.area, 'Singaraja');
      expect(kos.monthlyPrice, 750000);
      expect(kos.facilities, ['WiFi', 'AC']);
      expect(kos.isAvailable, isTrue);
      expect(kos.description, 'Dekat kampus');

      final payload = kos.toPayload(ownerIdOverride: 'owner-2');
      expect(payload['owner_id'], 'owner-2');
      expect(payload['monthly_price'], 750000);
      expect(payload['facilities'], ['WiFi', 'AC']);
    });

    test('formatRupiah memformat angka ribuan dengan titik', () {
      expect(formatRupiah(750000), 'Rp750.000');
      expect(formatRupiah(1250000), 'Rp1.250.000');
    });
  });
}

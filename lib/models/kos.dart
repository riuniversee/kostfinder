/// Daftar fasilitas utama yang digunakan pada filter dan form input kos.
const List<String> kMainFacilities = [
  'WiFi',
  'AC',
  'Kamar Mandi Dalam',
  'Parkir',
  'Dapur',
  'Kasur',
];

/// Model data kos sesuai skema tabel `public.kos` di Supabase.
class Kos {
  const Kos({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.area,
    required this.monthlyPrice,
    required this.facilities,
    required this.isAvailable,
    required this.description,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String ownerId;
  final String name;
  final String area;
  final int monthlyPrice;
  final List<String> facilities;
  final bool isAvailable;
  final String description;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Kos.fromJson(Map<String, dynamic> json) {
    final rawFacilities = json['facilities'];
    final parsedFacilities = rawFacilities is List
        ? rawFacilities.map((item) => item.toString()).toList()
        : <String>[];

    return Kos(
      id: (json['id'] ?? '').toString(),
      ownerId: (json['owner_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      area: (json['area'] ?? '').toString(),
      monthlyPrice: (json['monthly_price'] as num?)?.toInt() ?? 0,
      facilities: parsedFacilities,
      isAvailable: (json['is_available'] as bool?) ?? true,
      description: (json['description'] ?? '').toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  /// Payload untuk operasi INSERT/UPDATE pada tabel `public.kos`.
  Map<String, dynamic> toPayload({String? ownerIdOverride}) {
    final payload = <String, dynamic>{
      'name': name.trim(),
      'area': area.trim(),
      'monthly_price': monthlyPrice,
      'facilities': facilities,
      'is_available': isAvailable,
      'description': description.trim(),
    };
    final effectiveOwnerId = ownerIdOverride ?? ownerId;
    if (effectiveOwnerId.isNotEmpty) {
      payload['owner_id'] = effectiveOwnerId;
    }
    return payload;
  }

  Kos copyWith({
    String? id,
    String? ownerId,
    String? name,
    String? area,
    int? monthlyPrice,
    List<String>? facilities,
    bool? isAvailable,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Kos(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      area: area ?? this.area,
      monthlyPrice: monthlyPrice ?? this.monthlyPrice,
      facilities: facilities ?? this.facilities,
      isAvailable: isAvailable ?? this.isAvailable,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

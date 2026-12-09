import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kos.dart';
import '../providers/auth_provider.dart';
import '../providers/kos_provider.dart';

/// Form tambah atau ubah data kos milik pemilik (US05 & US06).
class KosFormScreen extends StatefulWidget {
  const KosFormScreen({super.key, this.existingKos});

  final Kos? existingKos;

  @override
  State<KosFormScreen> createState() => _KosFormScreenState();
}

class _KosFormScreenState extends State<KosFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _areaController;
  late final TextEditingController _priceController;
  late final TextEditingController _descriptionController;

  late final List<String> _selectedFacilities;
  late bool _isAvailable;
  String? _submitError;

  bool get _isEdit => widget.existingKos != null;

  @override
  void initState() {
    super.initState();
    final kos = widget.existingKos;
    _nameController = TextEditingController(text: kos?.name ?? '');
    _areaController = TextEditingController(text: kos?.area ?? '');
    _priceController = TextEditingController(
      text: kos != null ? kos.monthlyPrice.toString() : '',
    );
    _descriptionController = TextEditingController(text: kos?.description ?? '');
    _selectedFacilities = List<String>.from(kos?.facilities ?? const []);
    _isAvailable = kos?.isAvailable ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _areaController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final ownerId = context.read<AuthProvider>().currentUserId;
    if (ownerId == null || ownerId.isEmpty) {
      setState(() {
        _submitError = 'Sesi login tidak ditemukan. Silakan masuk ulang.';
      });
      return;
    }

    setState(() {
      _submitError = null;
    });

    final price = int.parse(_priceController.text.trim());
    final kosProvider = context.read<KosProvider>();

    final draft = Kos(
      id: widget.existingKos?.id ?? '',
      ownerId: widget.existingKos?.ownerId ?? ownerId,
      name: _nameController.text.trim(),
      area: _areaController.text.trim(),
      monthlyPrice: price,
      facilities: List<String>.unmodifiable(_selectedFacilities),
      isAvailable: _isAvailable,
      description: _descriptionController.text.trim(),
    );

    final error = _isEdit
        ? await kosProvider.updateKos(kos: draft, ownerId: ownerId)
        : await kosProvider.createKos(kos: draft, ownerId: ownerId);

    if (!mounted) return;
    if (error != null) {
      // Pertahankan seluruh isian formulir saat gagal simpan (US05-AC2).
      setState(() {
        _submitError = error;
      });
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEdit
              ? 'Data kos berhasil diperbarui.'
              : 'Data kos baru berhasil ditambahkan.',
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.watch<KosProvider>().isSubmitting;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Ubah Data Kos' : 'Tambah Kos Baru'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 72),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_submitError != null) ...[
                Material(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      _submitError!,
                      style: TextStyle(color: Colors.red.shade900),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Kos *',
                  hintText: 'Contoh: Kos Melati',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if ((value ?? '').trim().isEmpty) {
                    return 'Nama kos wajib diisi.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _areaController,
                decoration: const InputDecoration(
                  labelText: 'Area / Wilayah *',
                  hintText: 'Contoh: Singaraja',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if ((value ?? '').trim().isEmpty) {
                    return 'Area kos wajib diisi.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Harga per Bulan (Rp) *',
                  hintText: 'Contoh: 750000',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final parsed = int.tryParse((value ?? '').trim());
                  if (parsed == null || parsed <= 0) {
                    return 'Harga bulanan harus berupa angka lebih dari 0.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              const Text(
                'Fasilitas Utama',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: kMainFacilities.map((facility) {
                  final selected = _selectedFacilities.contains(facility);
                  return FilterChip(
                    label: Text(facility),
                    selected: selected,
                    onSelected: isSubmitting
                        ? null
                        : (value) {
                            setState(() {
                              if (value) {
                                _selectedFacilities.add(facility);
                              } else {
                                _selectedFacilities.remove(facility);
                              }
                            });
                          },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Kamar Tersedia'),
                subtitle: Text(
                  _isAvailable
                      ? 'Kos tampil dengan status Tersedia'
                      : 'Kos tampil dengan status Penuh',
                ),
                value: _isAvailable,
                onChanged: isSubmitting
                    ? null
                    : (value) {
                        setState(() {
                          _isAvailable = value;
                        });
                      },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  hintText: 'Tambahkan detail aturan atau jarak ke kampus',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: isSubmitting ? null : _save,
                child: isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

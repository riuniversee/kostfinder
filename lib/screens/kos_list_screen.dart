import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kos.dart';
import '../providers/auth_provider.dart';
import '../providers/kos_provider.dart';
import '../utils/formatters.dart';
import 'about_screen.dart';
import 'auth_screen.dart';
import 'kos_detail_screen.dart';
import 'owner_kos_list_screen.dart';

/// Beranda publik tanpa login untuk Pencari Kos (US01 & US02).
class KosListScreen extends StatefulWidget {
  const KosListScreen({super.key});

  @override
  State<KosListScreen> createState() => _KosListScreenState();
}

class _KosListScreenState extends State<KosListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<KosProvider>().loadKosList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openOwnerArea() {
    final isLoggedIn = context.read<AuthProvider>().isLoggedIn;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            isLoggedIn ? const OwnerKosListScreen() : const AuthScreen(),
      ),
    );
  }

  Future<void> _openFilterSheet() async {
    final provider = context.read<KosProvider>();
    final maxPriceController = TextEditingController(
      text: provider.maxPrice != null ? provider.maxPrice.toString() : '',
    );
    final selected = List<String>.from(provider.selectedFacilities);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Filter Kos',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: maxPriceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Harga maksimal per bulan (Rp)',
                      hintText: 'Contoh: 800000',
                      border: OutlineInputBorder(),
                    ),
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
                      final active = selected.contains(facility);
                      return FilterChip(
                        label: Text(facility),
                        selected: active,
                        onSelected: (value) {
                          setSheetState(() {
                            if (value) {
                              selected.add(facility);
                            } else {
                              selected.remove(facility);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            _searchController.clear();
                            provider.resetFilters();
                          },
                          child: const Text('Reset Filter'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            final parsedPrice = int.tryParse(
                              maxPriceController.text.trim(),
                            );
                            Navigator.of(sheetContext).pop();
                            provider.applyFilters(
                              maxPrice: (parsedPrice != null && parsedPrice > 0)
                                  ? parsedPrice
                                  : null,
                              facilities: selected,
                            );
                          },
                          child: const Text('Terapkan'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    maxPriceController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KosProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('KosFinder'),
        actions: [
          TextButton.icon(
            onPressed: _openOwnerArea,
            icon: const Icon(Icons.manage_accounts_outlined),
            label: const Text('Pemilik Kos'),
          ),
          IconButton(
            tooltip: 'Tentang Aplikasi',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
              );
            },
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    decoration: const InputDecoration(
                      labelText: 'Cari nama atau area kos',
                      hintText: 'Contoh: Melati atau Singaraja',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: provider.updateSearch,
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.tonalIcon(
                  onPressed: _openFilterSheet,
                  icon: const Icon(Icons.tune),
                  label: const Text('Filter'),
                ),
              ],
            ),
            if (provider.hasActiveFilter) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          if (provider.maxPrice != null)
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Chip(
                                label: Text(
                                  'Maks ${formatRupiah(provider.maxPrice!)}',
                                ),
                              ),
                            ),
                          ...provider.selectedFacilities.map(
                            (facility) => Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Chip(label: Text(facility)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (provider.items.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        _searchController.clear();
                        provider.resetFilters();
                      },
                      child: const Text('Reset Filter'),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Expanded(
              child: _buildBody(provider),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(KosProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              provider.errorMessage!,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: provider.loadKosList,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (provider.items.isEmpty) {
      if (provider.hasActiveFilter) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.search_off, size: 48, color: Colors.grey),
              const SizedBox(height: 12),
              const Text('Tidak ada kos yang cocok dengan pencarian/filter.'),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () {
                  _searchController.clear();
                  provider.resetFilters();
                },
                child: const Text('Reset Filter'),
              ),
            ],
          ),
        );
      }

      return const Center(
        child: Text('Belum ada kos tersedia'),
      );
    }

    return RefreshIndicator(
      onRefresh: provider.loadKosList,
      child: ListView.builder(
        itemCount: provider.items.length,
        itemBuilder: (context, index) {
          final kos = provider.items[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.home_outlined),
              ),
              title: Text(
                kos.name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                '${kos.area} • ${formatRupiah(kos.monthlyPrice)}/bulan',
              ),
              trailing: Chip(
                label: Text(kos.isAvailable ? 'Tersedia' : 'Penuh'),
                visualDensity: VisualDensity.compact,
              ),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => KosDetailScreen(
                      kosId: kos.id,
                      initialKos: kos,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

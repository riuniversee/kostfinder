import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kos.dart';
import '../providers/kos_provider.dart';
import '../utils/formatters.dart';

/// Halaman detail informasi kos (US03).
class KosDetailScreen extends StatefulWidget {
  const KosDetailScreen({
    super.key,
    required this.kosId,
    this.initialKos,
  });

  final String kosId;
  final Kos? initialKos;

  @override
  State<KosDetailScreen> createState() => _KosDetailScreenState();
}

class _KosDetailScreenState extends State<KosDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<KosProvider>().loadKosDetail(
            widget.kosId,
            initialKos: widget.initialKos,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KosProvider>();
    final kos = provider.selectedKos;

    return Scaffold(
      appBar: AppBar(
        title: Text(kos?.name ?? 'Detail Kos'),
      ),
      body: Builder(
        builder: (context) {
          if (provider.isDetailLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.detailErrorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
                    const SizedBox(height: 12),
                    Text(
                      provider.detailErrorMessage!,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => provider.loadKosDetail(
                        widget.kosId,
                        initialKos: widget.initialKos,
                      ),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (kos == null) {
            return const Center(child: Text('Data kos tidak ditemukan.'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                kos.name,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Chip(
                              label: Text(
                                kos.isAvailable ? 'Tersedia' : 'Penuh',
                              ),
                              backgroundColor: kos.isAvailable
                                  ? Colors.green.shade100
                                  : Colors.red.shade100,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${formatRupiah(kos.monthlyPrice)} / bulan',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined, size: 18),
                            const SizedBox(width: 6),
                            Expanded(child: Text('Area: ${kos.area}')),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Fasilitas Utama',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                if (kos.facilities.isEmpty)
                  const Text('Belum ada informasi fasilitas.')
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: kos.facilities
                        .map((item) => Chip(label: Text(item)))
                        .toList(),
                  ),
                const SizedBox(height: 16),
                Text(
                  'Deskripsi',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  kos.description.isEmpty
                      ? 'Belum ada deskripsi tambahan.'
                      : kos.description,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

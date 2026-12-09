import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kos.dart';
import '../providers/auth_provider.dart';
import '../providers/kos_provider.dart';
import '../utils/formatters.dart';
import 'kos_form_screen.dart';

/// Layar pengelolaan daftar kos milik pemilik yang login (US05, US06, US07).
class OwnerKosListScreen extends StatefulWidget {
  const OwnerKosListScreen({super.key});

  @override
  State<OwnerKosListScreen> createState() => _OwnerKosListScreenState();
}

class _OwnerKosListScreenState extends State<OwnerKosListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadOwnerKos();
    });
  }

  void _loadOwnerKos() {
    final ownerId = context.read<AuthProvider>().currentUserId;
    if (ownerId != null && ownerId.isNotEmpty) {
      context.read<KosProvider>().loadOwnerKosList(ownerId);
    }
  }

  Future<void> _confirmDelete(Kos kos) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Data Kos'),
        content: Text('Yakin ingin menghapus "${kos.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final ownerId = context.read<AuthProvider>().currentUserId ?? '';
    final error = await context.read<KosProvider>().deleteKos(
          id: kos.id,
          ownerId: ownerId,
        );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error ?? 'Data kos berhasil dihapus.'),
      ),
    );
  }

  Future<void> _logout() async {
    final auth = context.read<AuthProvider>();
    final kosProvider = context.read<KosProvider>();
    final error = await auth.signOut();
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }
    kosProvider.clearOwnerItems();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final kosProvider = context.watch<KosProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Kos Saya'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: auth.isLoading ? null : _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const KosFormScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah Kos'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (auth.currentUserEmail != null) ...[
              Text(
                'Masuk sebagai: ${auth.currentUserEmail}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
            ],
            Expanded(
              child: _buildList(kosProvider),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(KosProvider provider) {
    if (provider.isOwnerLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.ownerErrorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(provider.ownerErrorMessage!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _loadOwnerKos,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (provider.ownerItems.isEmpty) {
      return const Center(
        child: Text('Anda belum memiliki data kos. Ketuk Tambah Kos untuk memulai.'),
      );
    }

    return ListView.builder(
      itemCount: provider.ownerItems.length,
      itemBuilder: (context, index) {
        final kos = provider.ownerItems[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            title: Text(
              kos.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '${kos.area} • ${formatRupiah(kos.monthlyPrice)}/bulan • '
              '${kos.isAvailable ? 'Tersedia' : 'Penuh'}',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Ubah',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: provider.isSubmitting
                      ? null
                      : () {
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => KosFormScreen(existingKos: kos),
                            ),
                          );
                        },
                ),
                IconButton(
                  tooltip: 'Hapus',
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed:
                      provider.isSubmitting ? null : () => _confirmDelete(kos),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

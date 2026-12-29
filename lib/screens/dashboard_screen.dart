import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/cleanup_category.dart';
import '../providers/app_provider.dart';
import '../core/secure_storage.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F0F0F),
        title: const Text('Snapwise',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.grey),
            onPressed: () async {
              await SecureStorage.clear();
              ref.read(immichClientProvider.notifier).state = null;
              if (context.mounted) context.go('/');
            },
          ),
        ],
      ),
      body: categories.when(
        loading: () => const Center(
            child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 16),
            Text('Scanning your library...',
                style: TextStyle(color: Colors.grey)),
          ],
        )),
        error: (e, _) => Center(
            child: Text('Error: $e',
                style: const TextStyle(color: Colors.redAccent))),
        data: (cats) => _buildList(context, cats),
      ),
    );
  }

  Widget _buildList(BuildContext context, List<CleanupCategory> cats) {
    final totalBytes =
        cats.fold<int>(0, (sum, c) => sum + c.groups.fold(0, (s, g) => s + g.assets.fold(0, (ss, a) => ss + a.fileSize)));
    final totalAssets = cats.fold<int>(0, (sum, c) => sum + c.totalAssets);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _StorageBanner(totalAssets: totalAssets, totalBytes: totalBytes),
        const SizedBox(height: 24),
        if (cats.isEmpty)
          const Center(
              child: Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Text('Your library looks clean! 🎉',
                style: TextStyle(color: Colors.grey, fontSize: 16)),
          ))
        else ...[
          ...cats.map((c) => _CategoryTile(
                category: c,
                onTap: () => context.push('/triage', extra: c),
              )),
          const SizedBox(height: 16),
          if (cats.isNotEmpty)
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => context.push('/triage', extra: cats.first),
                child: const Text('Start Full Cleanup',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
        ],
      ],
    );
  }
}

class _StorageBanner extends StatelessWidget {
  final int totalAssets;
  final int totalBytes;

  const _StorageBanner(
      {required this.totalAssets, required this.totalBytes});

  @override
  Widget build(BuildContext context) {
    final gb = totalBytes / (1024 * 1024 * 1024);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1C),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.cleaning_services, color: Colors.white, size: 32),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$totalAssets photos to review',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              Text('${gb.toStringAsFixed(1)} GB recoverable',
                  style: TextStyle(color: Colors.grey[400], fontSize: 13)),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final CleanupCategory category;
  final VoidCallback onTap;

  const _CategoryTile({required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1C1C1C),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Text(category.icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(category.title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(
                      '${category.totalAssets} items · ${category.storageSummary}',
                      style:
                          TextStyle(color: Colors.grey[500], fontSize: 13)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

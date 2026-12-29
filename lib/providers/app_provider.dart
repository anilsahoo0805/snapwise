import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/immich_client.dart';
import '../models/cleanup_category.dart';
import '../services/cleanup_service.dart';

final immichClientProvider = StateProvider<ImmichClient?>((ref) => null);

final cleanupServiceProvider = Provider<CleanupService?>((ref) {
  final client = ref.watch(immichClientProvider);
  if (client == null) return null;
  return CleanupService(client);
});

final categoriesProvider = FutureProvider<List<CleanupCategory>>((ref) async {
  final service = ref.watch(cleanupServiceProvider);
  if (service == null) return [];
  final results = await Future.wait([
    service.loadDuplicates(),
    service.loadBursts(),
    service.loadScreenshots(),
    service.loadLargeVideos(),
  ]);
  return results.where((c) => c.groups.isNotEmpty).toList();
});

final trashQueueProvider = StateProvider<List<String>>((ref) => []);

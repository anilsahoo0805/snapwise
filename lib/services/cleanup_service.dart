import '../core/immich_client.dart';
import '../models/asset.dart';
import '../models/cleanup_category.dart';

class CleanupService {
  final ImmichClient client;

  CleanupService(this.client);

  Future<CleanupCategory> loadDuplicates() async {
    final raw = await client.getDuplicates();
    final groups = raw.map((set) {
      final assets = (set['assets'] as List<dynamic>)
          .map((a) => Asset.fromJson(a as Map<String, dynamic>))
          .toList();
      assets.sort((a, b) => b.fileSize.compareTo(a.fileSize));
      return CleanupGroup(assets: assets, suggestedKeepIndex: 0);
    }).toList();
    return CleanupCategory(type: CategoryType.duplicates, groups: groups);
  }

  Future<CleanupCategory> loadBursts() async {
    final raw = await client.getStacks();
    final groups = raw.map((stack) {
      final assets = (stack['assets'] as List<dynamic>)
          .map((a) => Asset.fromJson(a as Map<String, dynamic>))
          .toList();
      assets.sort((a, b) => b.fileSize.compareTo(a.fileSize));
      return CleanupGroup(assets: assets, suggestedKeepIndex: 0);
    }).toList();
    return CleanupCategory(type: CategoryType.bursts, groups: groups);
  }

  Future<CleanupCategory> loadScreenshots() async {
    final assets = await client.searchMetadata({
      'originalFileName': 'Screenshot',
      'page': 1,
      'size': 500,
    });
    final parsed = assets
        .map((a) => Asset.fromJson(a as Map<String, dynamic>))
        .toList();
    final groups = parsed.map((a) => CleanupGroup(assets: [a])).toList();
    return CleanupCategory(type: CategoryType.screenshots, groups: groups);
  }

  Future<CleanupCategory> loadLargeVideos() async {
    final assets = await client.searchMetadata({
      'type': 'VIDEO',
      'page': 1,
      'size': 200,
    });
    final parsed = assets
        .map((a) => Asset.fromJson(a as Map<String, dynamic>))
        .where((a) => a.fileSize > 100 * 1024 * 1024)
        .toList();
    parsed.sort((a, b) => b.fileSize.compareTo(a.fileSize));
    final groups = parsed.map((a) => CleanupGroup(assets: [a])).toList();
    return CleanupCategory(type: CategoryType.largeVideos, groups: groups);
  }
}

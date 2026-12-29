import 'asset.dart';

enum CategoryType { duplicates, bursts, screenshots, largeVideos }

class CleanupCategory {
  final CategoryType type;
  final List<CleanupGroup> groups;

  const CleanupCategory({required this.type, required this.groups});

  String get title => switch (type) {
        CategoryType.duplicates => 'Duplicates',
        CategoryType.bursts => 'Burst Shots',
        CategoryType.screenshots => 'Screenshots',
        CategoryType.largeVideos => 'Large Videos',
      };

  String get icon => switch (type) {
        CategoryType.duplicates => '🔁',
        CategoryType.bursts => '⚡',
        CategoryType.screenshots => '📸',
        CategoryType.largeVideos => '🎬',
      };

  int get totalAssets => groups.fold(0, (sum, g) => sum + g.assets.length);

  int get totalBytes => groups.fold(
      0, (sum, g) => sum + g.assets.fold(0, (s, a) => s + a.fileSize));

  String get storageSummary {
    final bytes = totalBytes;
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(0)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}

class CleanupGroup {
  final List<Asset> assets;
  final int suggestedKeepIndex;

  const CleanupGroup({required this.assets, this.suggestedKeepIndex = 0});
}

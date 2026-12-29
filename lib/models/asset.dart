class Asset {
  final String id;
  final String originalFileName;
  final DateTime fileCreatedAt;
  final int fileSize;
  final String type;
  final int? durationInSeconds;

  const Asset({
    required this.id,
    required this.originalFileName,
    required this.fileCreatedAt,
    required this.fileSize,
    required this.type,
    this.durationInSeconds,
  });

  factory Asset.fromJson(Map<String, dynamic> json) => Asset(
        id: json['id'] as String,
        originalFileName: json['originalFileName'] as String? ?? '',
        fileCreatedAt: DateTime.tryParse(json['fileCreatedAt'] as String? ?? '') ??
            DateTime.now(),
        fileSize: (json['exifInfo']?['fileSizeInByte'] as num?)?.toInt() ?? 0,
        type: json['type'] as String? ?? 'IMAGE',
        durationInSeconds: json['duration'] != null
            ? _parseDuration(json['duration'] as String)
            : null,
      );

  static int _parseDuration(String d) {
    final parts = d.split(':');
    if (parts.length != 3) return 0;
    return int.parse(parts[0]) * 3600 +
        int.parse(parts[1]) * 60 +
        double.parse(parts[2]).toInt();
  }

  String get displaySize {
    if (fileSize < 1024 * 1024) return '${(fileSize / 1024).toStringAsFixed(0)} KB';
    return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  bool get isVideo => type == 'VIDEO';
}

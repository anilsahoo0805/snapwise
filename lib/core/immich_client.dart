import 'package:dio/dio.dart';

class ImmichClient {
  final Dio _dio;
  final String baseUrl;
  final String apiKey;

  ImmichClient({required this.baseUrl, required this.apiKey})
      : _dio = Dio(BaseOptions(
          baseUrl: baseUrl.endsWith('/') ? baseUrl : '$baseUrl/',
          headers: {'x-api-key': apiKey},
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 30),
        ));

  Future<void> ping() async {
    await _dio.get('api/server/ping');
  }

  Future<List<dynamic>> getDuplicates() async {
    final res = await _dio.get('api/duplicates');
    return res.data as List<dynamic>;
  }

  Future<List<dynamic>> getStacks() async {
    final res = await _dio.get('api/stacks');
    return res.data as List<dynamic>;
  }

  Future<List<dynamic>> searchMetadata(Map<String, dynamic> body) async {
    final res = await _dio.post('api/search/metadata', data: body);
    final assets = res.data['assets'];
    return assets['items'] as List<dynamic>;
  }

  Future<void> trashAssets(List<String> ids) async {
    await _dio.delete('api/assets', data: {'ids': ids});
  }

  Future<void> emptyTrash() async {
    await _dio.post('api/trash/empty');
  }

  Future<void> restoreTrash() async {
    await _dio.post('api/trash/restore');
  }

  Future<Map<String, dynamic>> getStatistics() async {
    final res = await _dio.get('api/assets/statistics');
    return res.data as Map<String, dynamic>;
  }

  String thumbnailUrl(String assetId) =>
      '${baseUrl}api/assets/$assetId/thumbnail?size=preview&key=$apiKey';

  String originalUrl(String assetId) =>
      '${baseUrl}api/assets/$assetId/original?key=$apiKey';
}

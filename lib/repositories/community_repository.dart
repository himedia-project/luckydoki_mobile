import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/dio_client.dart';
import '../../models/comment_model.dart';
import '../../models/community_model.dart';

final communityRepositoryProvider = Provider<CommunityRepository>((ref) {
  return CommunityRepository(ref.watch(dioProvider));
});

class CommunityRepository {
  CommunityRepository(this._dio);
  final Dio _dio;

  Future<CommunityPageResponse> getCommunities({
    int page = 1,
    int size = 10,
    String? searchKeyword,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/community/list/page',
      queryParameters: {
        'page': page,
        'size': size,
        if (searchKeyword != null && searchKeyword.trim().isNotEmpty)
          'searchKeyword': searchKeyword.trim(),
      },
    );
    return CommunityPageResponse.fromJson(res.data ?? {});
  }

  Future<CommunityModel> getCommunityDetail(int id) async {
    final res = await _dio.get<Map<String, dynamic>>('/community/detail/$id');
    return CommunityModel.fromJson(res.data ?? {});
  }

  Future<void> createCommunity({
    required String title,
    required String content,
    List<String> tagStrList = const [],
    List<int> productIds = const [],
    List<String> filePaths = const [],
  }) async {
    final formData = FormData();
    formData.fields.add(MapEntry('title', title));
    formData.fields.add(MapEntry('content', content));
    for (final tag in tagStrList) {
      formData.fields.add(MapEntry('tagStrList', tag));
    }
    for (final pid in productIds) {
      formData.fields.add(MapEntry('productIds', pid.toString()));
    }
    for (final path in filePaths) {
      formData.files.add(MapEntry('files', await MultipartFile.fromFile(path)));
    }
    await _dio.post('/community', data: formData);
  }

  Future<void> deleteCommunity(int id) async {
    await _dio.delete('/community/$id');
  }

  Future<List<CommentModel>> getComments(int communityId) async {
    final res =
        await _dio.get<List<dynamic>>('/community/$communityId/comment/list');
    return (res.data ?? [])
        .whereType<Map>()
        .map((e) => CommentModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<CommentModel> postComment(int communityId, String content) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/community/$communityId/comment',
      data: {'content': content},
    );
    return CommentModel.fromJson(res.data ?? {});
  }

  Future<void> deleteComment(int communityId, int commentId) async {
    await _dio.delete('/community/$communityId/comment/$commentId');
  }
}

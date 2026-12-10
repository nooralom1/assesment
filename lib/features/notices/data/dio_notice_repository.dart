import 'package:assesment/features/notices/domain/notice.dart';
import 'package:assesment/features/notices/domain/notice_repository.dart';
import 'package:dio/dio.dart';

class DioNoticeRepository implements NoticeRepository {
  DioNoticeRepository(this._dio);
  final Dio _dio;

  @override
  Future<List<Notice>> fetch({bool unreadOnly = false}) async {
    final result = await _dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: unreadOnly ? {'filter': 'unread'} : null,
    );
    return (result.data!['notices'] as List<dynamic>)
        .map((value) {
          final json = value as Map<String, dynamic>;
          return Notice(
            id: json['id'] as String,
            category: json['category'] as String,
            titleEn: json['title_en'] as String,
            titleBn: json['title_bn'] as String,
            bodyEn: json['body_en'] as String,
            bodyBn: json['body_bn'] as String,
            publishedAt: json['published_at'] as String,
            isRead: json['is_read'] as bool,
          );
        })
        .toList(growable: false);
  }

  @override
  Future<void> markRead(String id) async {
    await _dio.post<dynamic>('/notices/$id/read');
  }

  @override
  Future<void> markAllRead() async {
    await _dio.post<dynamic>('/notices/read-all');
  }
}

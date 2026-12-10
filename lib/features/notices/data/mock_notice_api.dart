import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/notice_repository.dart';

/// Local, deterministic HTTP simulation; no request leaves the device.
class MockNoticeApi implements HttpClientAdapter, NoticeDebug {
  MockNoticeApi({
    required this.loadJson,
    required this.preferences,
    required this.isOnline,
    this.loadDelay = const Duration(seconds: 5),
    this.saveDelay = const Duration(milliseconds: 500),
  });

  final Future<String> Function() loadJson;
  final SharedPreferences preferences;
  final Future<bool> Function() isOnline;
  final Duration loadDelay;
  final Duration saveDelay;
  static const storageKey = 'notice101.read_ids.v1';
  List<Map<String, dynamic>>? _notices;
  bool _failLoad = false;
  bool _failSave = false;
  bool _empty = false;

  @override
  bool get empty => _empty;
  @override
  void failNextLoad() => _failLoad = true;
  @override
  void failNextSave() => _failSave = true;
  @override
  void setEmpty(bool value) => _empty = value;

  Future<List<Map<String, dynamic>>> _load() async {
    if (_notices != null) return _notices!;
    final data = jsonDecode(await loadJson()) as Map<String, dynamic>;
    final list = (data['notices'] as List<dynamic>)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final saved = preferences.getStringList(storageKey);
    if (saved != null) {
      for (final item in list) {
        item['is_read'] = saved.contains(item['id']);
      }
    }
    return _notices = list;
  }

  ResponseBody _response(int status, Map<String, dynamic> body) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final isLoad = options.method == 'GET';
    final fail = isLoad ? _failLoad : _failSave;
    if (isLoad) {
      _failLoad = false;
    } else {
      _failSave = false;
    }
    await Future<void>.delayed(isLoad ? loadDelay : saveDelay);
    if (fail || !await isOnline()) {
      return _response(503, {'message': 'Unavailable'});
    }
    final items = await _load();
    if (isLoad && options.path == '/notices') {
      final unread = options.queryParameters['filter'] == 'unread';
      return _response(200, {
        'server_time': DateTime.now().toIso8601String(),
        'notices': _empty
            ? []
            : items.where((n) => !unread || n['is_read'] == false).toList(),
      });
    }
    if (options.method != 'POST') return _response(404, {});
    final all = options.path == '/notices/read-all';
    final match = RegExp(r'^/notices/([^/]+)/read$').firstMatch(options.path);
    if (!all && match == null) return _response(404, {});
    final id = match?.group(1);
    if (!all && !items.any((n) => n['id'] == id)) {
      return _response(404, {});
    }
    final changed = items
        .where((n) => (all || n['id'] == id) && n['is_read'] == false)
        .toList();
    final readIds = items
        .where((n) => n['is_read'] == true || changed.contains(n))
        .map((n) => n['id'] as String)
        .toList();
    // Persist first; a failed write does not mutate the mock server state.
    if (!await preferences.setStringList(storageKey, readIds)) {
      return _response(500, {});
    }
    for (final n in changed) {
      n['is_read'] = true;
    }
    return _response(
      200,
      all ? {'updated': changed.length} : {'id': id, 'is_read': true},
    );
  }

  @override
  void close({bool force = false}) {}
}

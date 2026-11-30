import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vocechat_client/features/settings/data/server_files_api.dart';

void main() {
  test('sends Web-compatible filters and excludes expired files', () async {
    final dio = Dio();
    addTearDown(dio.close);
    late RequestOptions request;
    final rows = [
      _row(1, expired: true),
      _row(2),
      _row(3, properties: '{invalid metadata'),
    ];
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      request = options;
      handler.resolve(Response<List<dynamic>>(
        requestOptions: options,
        data: rows,
      ));
    }));

    final page = await ServerFilesApi(dio).list((
      page: 1,
      channelId: 42,
      recentDays: 7,
      kind: ServerFileKind.images,
    ));

    expect(request.path, '/api/admin/system/files');
    expect(request.queryParameters, {
      'page': 1,
      'page_size': ServerFilesApi.pageSize,
      'gid': 42,
      'file_type': 'Image',
      'creation_time_type': 'Day7',
    });
    expect(page.files.map((file) => file.mid), [3, 2]);
    expect(page.files.map((file) => file.name), ['3.png', 'photo.png']);
    expect(page.files.every((file) => file.mimeType == 'image/png'), isTrue);
    expect(page.hasNext, isFalse);
  });

  test('a full page of expired results still permits the next page', () async {
    final dio = Dio();
    addTearDown(dio.close);
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      handler.resolve(Response<List<dynamic>>(
        requestOptions: options,
        data: List.generate(
            ServerFilesApi.pageSize, (mid) => _row(mid, expired: true)),
      ));
    }));

    final page = await ServerFilesApi(dio).list((
      page: 0,
      channelId: null,
      recentDays: null,
      kind: null,
    ));

    expect(page.files, isEmpty);
    expect(page.hasNext, isTrue);
  });
}

Map<String, dynamic> _row(
  int mid, {
  bool expired = false,
  String properties =
      '{"name":"photo.png","size":210,"content_type":"image/png"}',
}) =>
    {
      'mid': mid,
      'from_uid': 1,
      'gid': 42,
      'content': '2026/11/30/$mid.png',
      'content_type': 'image/png',
      'properties': properties,
      'created_at': 1700000000000 + mid,
      'expired': expired,
    };

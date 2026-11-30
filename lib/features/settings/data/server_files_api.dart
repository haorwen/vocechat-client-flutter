import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';

enum ServerFileKind {
  documents('Doc'),
  pdf('PDF'),
  images('Image'),
  audio('Audio'),
  video('Video');

  const ServerFileKind(this.queryValue);

  final String queryValue;
}

typedef ServerFileFilter = ({
  int page,
  int? channelId,
  int? recentDays,
  ServerFileKind? kind,
});

class ServerFile {
  const ServerFile({
    required this.mid,
    required this.path,
    required this.properties,
    required this.createdAt,
    required this.expired,
    required this.uploaderId,
    required this.channelId,
  });

  final int mid;
  final String path;
  final Map<String, dynamic> properties;
  final int createdAt;
  final bool expired;
  final int uploaderId;
  final int channelId;

  String get name => properties['name'] as String? ?? path.split('/').last;
  String get mimeType => properties['content_type'] as String;
  int get size => (properties['size'] as num?)?.toInt() ?? 0;

  factory ServerFile.fromJson(Map<String, dynamic> json) {
    Object? metadata = json['properties'];
    if (metadata is String) {
      try {
        metadata = jsonDecode(metadata);
      } on FormatException {
        metadata = null;
      }
    }
    final properties = metadata is Map
        ? Map<String, dynamic>.from(metadata)
        : <String, dynamic>{};
    if (properties['name'] is! String || properties['name'] == '') {
      properties.remove('name');
    }
    for (final key in ['size', 'width', 'height']) {
      if (properties[key] is! num) properties.remove(key);
    }
    if (properties['content_type'] is! String ||
        properties['content_type'] == '') {
      final mime = json['content_type'];
      properties['content_type'] = mime is String && mime.contains('/')
          ? mime
          : 'application/octet-stream';
    }
    return ServerFile(
      mid: (json['mid'] as num).toInt(),
      path: json['content'] as String,
      properties: properties,
      createdAt: (json['created_at'] as num).toInt(),
      expired: json['expired'] == true,
      uploaderId: (json['from_uid'] as num).toInt(),
      channelId: (json['gid'] as num).toInt(),
    );
  }
}

class ServerFilePage {
  const ServerFilePage(this.files, {required this.hasNext});

  final List<ServerFile> files;
  final bool hasNext;
}

class ServerFilesApi {
  const ServerFilesApi(this._dio);

  static const pageSize = 30;
  final Dio _dio;

  Future<ServerFilePage> list(ServerFileFilter filter) async {
    final resp = await _dio.get<List<dynamic>>(
      '/api/admin/system/files',
      queryParameters: {
        'page': filter.page,
        'page_size': pageSize,
        if (filter.channelId != null) 'gid': filter.channelId,
        if (filter.kind != null) 'file_type': filter.kind!.queryValue,
        if (filter.recentDays != null)
          'creation_time_type': 'Day${filter.recentDays}',
      },
    );
    final rows = resp.data ?? const [];
    final files = rows
        .map(
            (row) => ServerFile.fromJson(Map<String, dynamic>.from(row as Map)))
        .where((file) => !file.expired)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return ServerFilePage(files, hasNext: rows.length == pageSize);
  }
}

final serverFilesProvider =
    FutureProvider.autoDispose.family<ServerFilePage, ServerFileFilter>(
  (ref, filter) => ServerFilesApi(ref.watch(dioProvider)).list(filter),
);

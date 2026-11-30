import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/storage/account_store.dart';

final emailNotificationPreferenceProvider =
    FutureProvider.autoDispose<bool?>((ref) async {
  final account = ref.watch(
    accountStoreProvider.select((state) => state.valueOrNull?.currentAccountId),
  );
  if (account == null) return null;
  final dio = ref.watch(dioProvider);
  try {
    final common =
        await dio.get<Map<String, dynamic>>('/api/admin/system/common');
    if (common.data?['msg_smtp_notify_enable'] != true) return null;
    final me = await dio.get<Map<String, dynamic>>('/api/user/me');
    return me.data?['msg_smtp_notify_enable'] == true;
  } on DioException catch (error) {
    if (const {403, 404, 405}.contains(error.response?.statusCode)) return null;
    rethrow;
  }
});

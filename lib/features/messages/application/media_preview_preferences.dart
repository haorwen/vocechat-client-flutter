import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/preference_write.dart';

enum MediaPreviewMode { anyNetwork, wifiOnly, manual }

final mediaPreviewModeProvider =
    AsyncNotifierProvider<MediaPreviewPreferences, MediaPreviewMode>(
  MediaPreviewPreferences.new,
);

class MediaPreviewPreferences extends AsyncNotifier<MediaPreviewMode> {
  static const _key = 'chat.mediaPreviewMode';
  Future<void> _writes = Future.value();

  @override
  Future<MediaPreviewMode> build() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_key);
      return MediaPreviewMode.values
              .where((mode) => mode.name == saved)
              .firstOrNull ??
          MediaPreviewMode.anyNetwork;
    } catch (_) {
      return MediaPreviewMode.anyNetwork;
    }
  }

  Future<void> setMode(MediaPreviewMode mode) {
    final write = _writes.catchError((Object _) {}).then((_) async {
      final prefs = await SharedPreferences.getInstance();
      await requirePreferenceWrite(prefs, prefs.setString(_key, mode.name));
      state = AsyncData(mode);
    });
    _writes = write;
    return write;
  }
}

final mediaPreviewWifiProvider = StreamProvider.autoDispose<bool>((ref) async* {
  bool wifiOrEthernet(List<ConnectivityResult> interfaces) =>
      interfaces.contains(ConnectivityResult.wifi) ||
      interfaces.contains(ConnectivityResult.ethernet);

  final connectivity = Connectivity();
  yield wifiOrEthernet(await connectivity.checkConnectivity());
  yield* connectivity.onConnectivityChanged.map(wifiOrEthernet).distinct();
});

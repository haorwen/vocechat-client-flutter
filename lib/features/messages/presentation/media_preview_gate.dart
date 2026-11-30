import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../application/media_preview_preferences.dart';

/// Defers mounting network-backed previews until the preference allows it or
/// the user explicitly requests this attachment.
class MediaPreviewGate extends ConsumerStatefulWidget {
  const MediaPreviewGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<MediaPreviewGate> createState() => _MediaPreviewGateState();
}

class _MediaPreviewGateState extends ConsumerState<MediaPreviewGate> {
  bool _requested = false;

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(mediaPreviewModeProvider).valueOrNull;
    final automatic = switch (mode) {
      MediaPreviewMode.anyNetwork => true,
      MediaPreviewMode.wifiOnly =>
        ref.watch(mediaPreviewWifiProvider).valueOrNull == true,
      MediaPreviewMode.manual || null => false,
    };
    if (_requested || automatic) return widget.child;
    return OutlinedButton.icon(
      onPressed: () => setState(() => _requested = true),
      icon: const Icon(Icons.perm_media_outlined, size: 18),
      label: Text(AppL10n.of(context).storageLoadMediaPreview),
    );
  }
}

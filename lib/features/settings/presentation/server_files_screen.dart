import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/privacy/email_privacy_provider.dart';
import '../../../core/utils/safe_text.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/application/auth_controller.dart';
import '../../contacts/application/user_directory_provider.dart';
import '../../messages/presentation/file_display_utils.dart';
import '../../messages/presentation/file_message_content.dart';
import '../data/server_files_api.dart';

Future<void> showServerFiles(BuildContext context) => showDialog<void>(
      context: context,
      builder: (_) => const Dialog.fullscreen(child: _ServerFilesScreen()),
    );

class _ServerFilesScreen extends ConsumerStatefulWidget {
  const _ServerFilesScreen();

  @override
  ConsumerState<_ServerFilesScreen> createState() => _ServerFilesScreenState();
}

class _ServerFilesScreenState extends ConsumerState<_ServerFilesScreen> {
  late final Object _session;
  int _page = 0;
  int? _channelId;
  int? _recentDays;
  ServerFileKind? _kind;

  @override
  void initState() {
    super.initState();
    // Bind this dialog to the account and server that opened it.
    _session = ref.read(emailPrivacyProvider).session;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final auth = ref.watch(authControllerProvider).valueOrNull;
    final session = ref.watch(emailPrivacyProvider.select((v) => v.session));
    final allowed = session == _session &&
        auth is AuthStateAuthenticated &&
        auth.user.isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.serverFilesTitle),
        leading: CloseButton(onPressed: () => Navigator.of(context).pop()),
      ),
      body: allowed
          ? SafeArea(child: _buildFileList(context))
          : Center(child: Text(l.serverFilesForbidden)),
    );
  }

  Widget _buildFileList(BuildContext context) {
    final l = AppL10n.of(context);
    final filter = (
      page: _page,
      channelId: _channelId,
      recentDays: _recentDays,
      kind: _kind,
    );
    final request = serverFilesProvider(filter);
    final results = ref.watch(request);
    final channels = ref.watch(groupDirectoryProvider).valueOrNull ??
        const <int, GroupSummary>{};
    final groups = channels.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    final canFilterChannels = groups.isNotEmpty;
    final users = ref.watch(userDirectoryProvider).valueOrNull ?? const {};

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              _FilterMenu<ServerFileKind>(
                label: l.serverFilesType,
                value: _kind,
                options: {
                  ServerFileKind.documents: l.serverFilesDocuments,
                  ServerFileKind.pdf: 'PDF',
                  ServerFileKind.images: l.serverFilesImages,
                  ServerFileKind.audio: l.serverFilesAudio,
                  ServerFileKind.video: l.serverFilesVideo,
                },
                onChange: (value) => setState(() {
                  _kind = value;
                  _page = 0;
                }),
              ),
              _FilterMenu<int>(
                label: l.serverFilesDate,
                value: _recentDays,
                options: {
                  for (final days in [1, 7, 30, 90, 180])
                    days: l.serverFilesLastDays(days),
                },
                onChange: (value) => setState(() {
                  _recentDays = value;
                  _page = 0;
                }),
              ),
              if (canFilterChannels || _channelId != null)
                _FilterMenu<int>(
                  label: l.serverFilesChannel,
                  value: _channelId,
                  options: {
                    if (_channelId != null && !channels.containsKey(_channelId))
                      _channelId!: '#$_channelId',
                    for (final group in groups) group.gid: safeText(group.name),
                  },
                  onChange: (value) => setState(() {
                    _channelId = value;
                    _page = 0;
                  }),
                ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: results.when(
            skipLoadingOnRefresh: false,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) {
              final status =
                  error is DioException ? error.response?.statusCode : null;
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(switch (status) {
                      403 => l.serverFilesForbidden,
                      404 || 405 => l.serverFilesUnavailable,
                      _ => l.serverFilesLoadFailed,
                    }),
                    if (!const {403, 404, 405}.contains(status))
                      TextButton(
                        onPressed: () => ref.invalidate(request),
                        child: Text(l.actionRetry),
                      ),
                  ],
                ),
              );
            },
            data: (page) {
              if (page.files.isEmpty) {
                return Center(child: Text(l.serverFilesEmpty));
              }
              return ListView.builder(
                key: ValueKey(filter),
                itemCount: page.files.length,
                itemBuilder: (context, index) {
                  final file = page.files[index];
                  final uploader =
                      users[file.uploaderId]?.name ?? '#${file.uploaderId}';
                  final channel = channels[file.channelId]?.name;
                  final date =
                      MaterialLocalizations.of(context).formatCompactDate(
                    DateTime.fromMillisecondsSinceEpoch(file.createdAt),
                  );
                  return ExpansionTile(
                    key: PageStorageKey((filter, file.mid)),
                    leading: Icon(iconForContentType(file.mimeType)),
                    title: Text(safeText(file.name),
                        overflow: TextOverflow.ellipsis),
                    subtitle: Text([
                      date,
                      safeText(uploader),
                      if (channel != null) '#${safeText(channel)}',
                      if (file.size > 0) formatBytes(file.size),
                    ].join(' · ')),
                    expandedAlignment: AlignmentDirectional.centerStart.resolve(
                      Directionality.of(context),
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    children: [
                      FileMessageContent(
                        content: file.path,
                        properties: file.properties,
                        cacheMedia: false,
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
        if (_page > 0 || results.asData?.value.hasNext == true)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: l.serverFilesPrevious,
                  onPressed: _page == 0 || results.isLoading
                      ? null
                      : () => setState(() => _page--),
                  icon: const Icon(Icons.navigate_before),
                ),
                Text(l.serverFilesPage(_page + 1)),
                IconButton(
                  tooltip: l.serverFilesNext,
                  onPressed: results.asData?.value.hasNext == true &&
                          !results.isLoading
                      ? () => setState(() => _page++)
                      : null,
                  icon: const Icon(Icons.navigate_next),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _FilterMenu<T> extends StatelessWidget {
  const _FilterMenu({
    required this.label,
    required this.value,
    required this.options,
    required this.onChange,
  });

  final String label;
  final T? value;
  final Map<T, String> options;
  final ValueChanged<T?> onChange;

  @override
  Widget build(BuildContext context) {
    final all = AppL10n.of(context).serverFilesAll;
    return SizedBox(
      width: 164,
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T?>(
            isDense: true,
            isExpanded: true,
            value: value,
            hint: Text(all),
            onChanged: onChange,
            items: [
              DropdownMenuItem<T?>(value: null, child: Text(all)),
              for (final entry in options.entries)
                DropdownMenuItem<T?>(
                  value: entry.key,
                  child: Text(entry.value, overflow: TextOverflow.ellipsis),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

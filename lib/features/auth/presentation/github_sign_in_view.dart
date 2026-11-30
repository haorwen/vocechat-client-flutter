import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../data/github_authorization.dart';

bool get supportsGithubSignIn =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS);

Future<String?> showGithubSignIn(
  BuildContext context,
  GithubAuthorization authorization,
) =>
    Navigator.of(context).push<String>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => _GithubSignInView(authorization),
      ),
    );

class _GithubSignInView extends StatefulWidget {
  const _GithubSignInView(this.authorization);

  final GithubAuthorization authorization;

  @override
  State<_GithubSignInView> createState() => _GithubSignInViewState();
}

class _GithubSignInViewState extends State<_GithubSignInView> {
  late final WebViewController _controller;
  String _host = 'github.com';
  int _progress = 0;
  bool _finished = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController();
    unawaited(_open());
  }

  Future<void> _open() async {
    try {
      await _controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      await _controller.setNavigationDelegate(NavigationDelegate(
        onNavigationRequest: _navigate,
        onPageStarted: (url) {
          final host = Uri.tryParse(url)?.host;
          if (mounted && host != null && host.isNotEmpty) {
            setState(() => _host = host);
          }
        },
        onProgress: (progress) {
          if (mounted) setState(() => _progress = progress);
        },
        onWebResourceError: (error) {
          if (mounted && error.isForMainFrame == true && !_finished) {
            setState(() => _failed = true);
          }
        },
      ));
      if (mounted) await _controller.loadRequest(widget.authorization.url);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  NavigationDecision _navigate(NavigationRequest request) {
    final url = Uri.tryParse(request.url);
    if (url == null || url.scheme != 'https' || url.userInfo.isNotEmpty) {
      return NavigationDecision.prevent;
    }
    final authorization = widget.authorization;
    if (!authorization.matchesCallback(url)) return NavigationDecision.navigate;
    if (!request.isMainFrame || !mounted || _finished) {
      return NavigationDecision.prevent;
    }

    _finished = true;
    final code = authorization.codeFrom(url);
    if (code != null ||
        url.queryParameters['error'] == 'access_denied' &&
            url.queryParameters['state'] == authorization.state) {
      Navigator.of(context).pop(code);
    } else {
      setState(() => _failed = true);
    }
    return NavigationDecision.prevent;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.authGithubSignIn),
            Text(
              _host,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      body: _failed
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l.authGithubFailed, textAlign: TextAlign.center),
              ),
            )
          : Column(
              children: [
                if (_progress < 100)
                  LinearProgressIndicator(value: _progress / 100),
                Expanded(child: WebViewWidget(controller: _controller)),
              ],
            ),
    );
  }
}

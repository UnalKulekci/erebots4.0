import 'package:material_ui/material_ui.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class KeycloakLoginPage extends StatelessWidget {
  final Uri loginUrl;
  final Uri redirectUri;

  const KeycloakLoginPage({
    super.key,
    required this.loginUrl,
    required this.redirectUri,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sign in")),
      body: InAppWebView(
        initialUrlRequest: URLRequest(
          url: WebUri.uri(loginUrl),
        ),
        shouldOverrideUrlLoading: (controller, navigationAction) async { // https://github.com/pichillilorenzo/flutter_inappwebview/blob/master/flutter_inappwebview/example/integration_test/in_app_webview/should_override_url_loading.dart:29
          final uri = navigationAction.request.url;
          if (uri != null && uri.toString().startsWith(redirectUri.toString())) {
            Navigator.of(context).pop(uri);
            return NavigationActionPolicy.CANCEL;
          }
          return NavigationActionPolicy.ALLOW;
        },
      ),
    );
  }
}
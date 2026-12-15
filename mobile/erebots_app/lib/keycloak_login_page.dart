import 'package:material_ui/material_ui.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class KeycloakLoginPage extends StatelessWidget {


  const KeycloakLoginPage({
    super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Sign in")),
      body: InAppWebView(
        initialUrlRequest: URLRequest(
          url: WebUri("https://www.youtube.com/watch?v=5PwhsXu8EVU&list=RDohNT3f9YP9E&index=2")
        )
        
      ),
    );
  }
}

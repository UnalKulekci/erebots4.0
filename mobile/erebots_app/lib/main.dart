import 'dart:io'; // SecurityContext, Platform

import 'package:erebots_app/keycloak_login_page.dart';
import 'package:flutter/foundation.dart'; // kDebugMode
import 'package:flutter/services.dart'; // rootBundle
import 'package:material_ui/material_ui.dart';


Future<void> main() async {
  // rootBundle needs the Flutter engine, so start it before runApp
  WidgetsFlutterBinding.ensureInitialized();

  // Only for local development on Android: Dart has its own list of trusted
  // certificates and does not read the ones installed in Android's settings.
  // Add the mkcert root certificate so https://app1-auth.erebots.local etc. are trusted.
  // See android-emulator-setup.md. Written with help from Claude (AI assistant).
  if (kDebugMode && Platform.isAndroid) {
    try {
      final cert = await rootBundle.load('assets/certs/rootCA.pem');
      SecurityContext.defaultContext
          .setTrustedCertificatesBytes(cert.buffer.asUint8List());
    } catch (e) {
      // The file is not in assets/certs/: the app still opens, but HTTPS calls will fail
      debugPrint('Certificate not found: see android-emulator-setup.md (Step 5)');
    }
  }

  runApp(const MaterialApp(home: KeycloakLoginPage()));
}

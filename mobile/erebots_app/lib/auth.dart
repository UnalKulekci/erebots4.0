// https://bdaya-dev.github.io/oidc/oidc-usage/
// https://openid.net/specs/openid-connect-discovery-1_0.html#ProviderConfig

import 'package:oidc/oidc.dart';
import 'package:oidc_default_store/oidc_default_store.dart';
import 'dart:io';

import 'assistant.dart';

Uri getRedirectUri() {
  if (Platform.isAndroid) {
    return Uri.parse('ch.hevs.erebots.erebotsapp:/callback'); // Android: uygulamaya geri doner
  } else {
    return Uri.parse('http://localhost:4100/callback');       // Windows: loopback port
  }
}

// Creaate a manager according to selected assistand on the assistant_picker_page.
OidcUserManager chooseManager(Assistant assistant) {
  return OidcUserManager.lazy(
    id: assistant.name, // each assistant keeps its tokens in its own box on the device

    discoveryDocumentUri: OidcUtils.getOpenIdConfigWellKnownUri(
      Uri.parse(assistant.iss), // e.g. https://auth.erebots.local/realms/personal
    ),
    clientCredentials: OidcClientAuthentication.none(
      clientId: assistant.clientId,
    ),

    store: OidcDefaultStore(),

    settings: OidcUserManagerSettings(
      redirectUri: getRedirectUri(),
      postLogoutRedirectUri: getRedirectUri(), // after sign out Keycloak sends the browser back here
      scope: ['openid', 'profile', 'email'],
      options: const OidcPlatformSpecificOptions(
        windows: OidcPlatformSpecificOptions_Native(flowTimeoutSeconds: 60),
      ),
    ),
  );
}

// The manager in use. At the start it belongs to the first assistant.
// The picker page replaces it when the user taps an assistant.
OidcUserManager manager = chooseManager(assistants[0]);

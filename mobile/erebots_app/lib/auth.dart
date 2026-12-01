// https://bdaya-dev.github.io/oidc/oidc-usage/
// https://openid.net/specs/openid-connect-discovery-1_0.html#ProviderConfig

import 'package:oidc/oidc.dart';
import 'package:oidc_default_store/oidc_default_store.dart';
import 'dart:io';

Uri getRedirectUri() {
  if (Platform.isAndroid) {
    return Uri.parse('ch.hevs.erebots.erebotsapp:/callback'); // Android: uygulamaya geri doner
  } else {
    return Uri.parse('http://localhost:4100/callback');       // Windows: loopback port
  }
}


final manager = OidcUserManager.lazy(
  
  discoveryDocumentUri: OidcUtils.getOpenIdConfigWellKnownUri(
    Uri.parse('https://auth.erebots.local/realms/erebots'), // projenin Keycloak'i (Docker)
  ),
  clientCredentials: const OidcClientAuthentication.none( 
    clientId: 'erebots-mobile',
  ),

  store: OidcDefaultStore(),

  settings: OidcUserManagerSettings(
    redirectUri: getRedirectUri(),
    scope: ['openid', 'profile', 'email'],
    options: const OidcPlatformSpecificOptions(
      windows: OidcPlatformSpecificOptions_Native(flowTimeoutSeconds: 120),
  ),
),
);
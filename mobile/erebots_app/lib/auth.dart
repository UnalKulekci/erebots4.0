// https://bdaya-dev.github.io/oidc/oidc-usage/
// https://openid.net/specs/openid-connect-discovery-1_0.html#ProviderConfig

import 'package:oidc/oidc.dart';
import 'package:oidc_default_store/oidc_default_store.dart';

final manager = OidcUserManager.lazy(
  
  discoveryDocumentUri: OidcUtils.getOpenIdConfigWellKnownUri(
    Uri.parse('http://localhost:8080/realms/myDemoRealm'), 
  ),
  clientCredentials: const OidcClientAuthentication.none( 
    clientId: 'erebots-mobile',
  ),

  store: OidcDefaultStore(),

  settings: OidcUserManagerSettings(
    redirectUri: Uri.parse('http://localhost:4100/callback'),
    scope: ['openid', 'profile', 'email'],
    options: const OidcPlatformSpecificOptions(
      windows: OidcPlatformSpecificOptions_Native(flowTimeoutSeconds: 120),
  ),
),
);
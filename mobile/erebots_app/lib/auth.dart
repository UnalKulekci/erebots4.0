// https://bdaya-dev.github.io/oidc/oidc-usage/
// https://openid.net/specs/openid-connect-discovery-1_0.html#ProviderConfig

import 'package:oidc/oidc.dart';
import 'package:oidc_default_store/oidc_default_store.dart';

final manager = OidcUserManager.lazy(
  discoveryDocumentUri: OidcUtils.getOpenIdConfigWellKnownUri(
    Uri.parse('http://localhost:8080/realms/myDemoRealm'), // Keycloak'im n erede → http://localhost:8080/realms/myDemoRealm/.well-known/openid-configuration
  ),
  clientCredentials: const OidcClientAuthentication.none( // // Ben hangi uygulamayım? Public client: secret yok, sadece client_id. Keycloak sayfasinda user create ederken ki degeri yazdim.
    clientId: 'erebots-mobile',
  ),

  store: OidcDefaultStore(), // // Token'ları nerede saklanacak . Dokumantasyonda boyle idi.

  // Adım 5: akışın ayrıntıları
  settings: OidcUserManagerSettings(
    redirectUri: Uri.parse('http://localhost:51234/callback'), // Keycloak'taki ile birebir aynı
    scope: ['openid', 'profile', 'email'],
  ),
);

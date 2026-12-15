// https://bdaya-dev.github.io/oidc/oidc-usage/
// https://openid.net/specs/openid-connect-discovery-1_0.html#ProviderConfig

import 'package:material_ui/material_ui.dart';
import 'package:oidc/oidc.dart';
import 'package:oidc_default_store/oidc_default_store.dart';
import 'dart:io';

import 'assistant.dart';
import 'keycloak_login_page.dart';

// Lets us open a page from this file, where there is no context.
// main.dart gives this key to MaterialApp.
final navigatorKey = GlobalKey<NavigatorState>();

Uri getRedirectUri() {
  if (Platform.isAndroid) {
    return Uri.parse('ch.hevs.erebots.erebotsapp:/callback'); // Android: back to the app
  } else {
    return Uri.parse('http://localhost:4100/callback');       // Windows: loopback port
  }
}

// The manager in use. At the start it belongs to the first assistant.
// The picker page replaces it when the user taps an assistant.
OidcUserManager manager = chooseManager(assistants[0]);


// Same as OidcUserManager, but the Keycloak login page opens inside the app
// (KeycloakLoginPage) instead of the outside browser. 
// This part is writing with claude !!

// It explains how to open the entry: within the app class WebView...
class WebViewUserManager extends OidcUserManager {
  // Passes the settings to OidcUserManager without changing them
  WebViewUserManager.lazy({
    required super.discoveryDocumentUri,
    required super.clientCredentials,
    required super.store,
    required super.settings,
    super.id,
  }) : super.lazy();

  // The oidc package calls this when the user taps "Sign in" or "Create account"
  @override
  Future<OidcAuthorizeResponse?> getAuthorizationResponse(
    OidcProviderMetadata metadata,
    OidcAuthorizeRequest request,
    OidcPlatformSpecificOptions options,
    Map<String, dynamic> preparationResult,
  ) async {
    // 1) The login address, with client_id, state, code_challenge...
    final loginUrl = request.generateUri(metadata.authorizationEndpoint!);
    debugPrint(loginUrl.toString());
    // 2) Open the login page and wait until it closes
    final responseUri = await navigatorKey.currentState!.push<Uri>(
      MaterialPageRoute(
        builder: (context) => KeycloakLoginPage(
          loginUrl: loginUrl,
          redirectUri: request.redirectUri,
        ),
      ),
    );

    // 3) The user went back without signing in
    if (responseUri == null) {
      return null;
    }

    // 4) Give the address to the package: it reads the code and gets the tokens
    return OidcEndpoints.parseAuthorizeResponse(responseUri: responseUri);
  }

  // The oidc package calls this when the user taps "Sign out"
  // I forgot logout - claud remind me it.
  @override
  Future<OidcEndSessionResponse?> getEndSessionResponse(
    OidcProviderMetadata metadata,
    OidcEndSessionRequest request,
    OidcPlatformSpecificOptions options,
    Map<String, dynamic> preparationResult,
  ) async {
    // 1) The logout address of Keycloak
    final logoutUrl = request.generateUri(metadata.endSessionEndpoint!);
    debugPrint(logoutUrl.toString());

    // 2) Open it inside the app and wait until the page closes
    final responseUri = await navigatorKey.currentState!.push<Uri>(
      MaterialPageRoute(
        builder: (context) => KeycloakLoginPage(
          loginUrl: logoutUrl,
          redirectUri: request.postLogoutRedirectUri!,
        ),
      ),
    );

    // 3) The user pressed the back arrow
    if (responseUri == null) {
      return null;
    }

    // 4) Give the answer to the package: it deletes the tokens on the device - Claude
    return OidcEndSessionResponse.fromJson(responseUri.queryParameters);
  }
}

// Creates a manager for the assistant selected on the assistant picker page.
// Specifies which assistant to log in to: iss, clientId, redirect, scope
OidcUserManager chooseManager(Assistant assistant) {
  return WebViewUserManager.lazy(
    id: assistant.name, // each assistant keeps its tokens in its own box on the device

    discoveryDocumentUri: OidcUtils.getOpenIdConfigWellKnownUri(
      Uri.parse(assistant.iss), // e.g. https://app1-auth.erebots.local/realms/erebots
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



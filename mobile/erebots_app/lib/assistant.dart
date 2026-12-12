// The assistants the user can choose from before signing in.
// Each assistant is a separate Erebots instance with its own server and its own Keycloak.

import 'package:flutter/foundation.dart'; // debugPrint
import 'package:http/http.dart' as http;

class Assistant {
  final String name;        // name shown on the screen
  final String description; // short text shown under the name
  final String url;         // address of the Erebots server (chat requests go here)
  final String iss;         // address of the Keycloak realm (login happens here)
  final String clientId;    // name of the client in Keycloak

  const Assistant({
    required this.name,
    required this.description,
    required this.url,
    required this.iss,
    required this.clientId,
  });
}

// The list of assistants in the app
final List<Assistant> assistants = [
  Assistant(
    name: 'Erebots',
    description: 'Unit conversions',
    url: 'https://app1.erebots.local',
    iss: 'https://app1-auth.erebots.local/realms/erebots',
    clientId: 'erebots-mobile',
  ),
  Assistant(
    name: 'Personal',
    description: 'Your personal notes and details',
    url: 'https://app2.erebots.local',
    iss: 'https://app2-auth.erebots.local/realms/erebots',
    clientId: 'erebots-mobile',
  ),

  // New assistants go here
];

// Finds the Keycloak address (iss) of a server.
// /api/auth/login sends the browser to Keycloak, e.g.
// https://app2-auth.erebots.local/realms/erebots/protocol/openid-connect/auth?...
// We do not follow it, we only read the address and keep the part before "/protocol/".
Future<String?> findKeycloak(String serverUrl) async {
  final request = http.Request('GET', Uri.parse('$serverUrl/api/auth/login'));
  request.followRedirects = false; // stay here, only read where it wants to go

  try {
    final response = await request.send();
    final location = response.headers['location']; // the Keycloak address
    if (location == null) return null;
    return location.split('/protocol/')[0];
  } catch (e) {
    debugPrint('Could not reach the server: $e');
    return null;
  }
}

// The assistant the user chose. At the start it is the first one.
// The picker page changes it when the user taps a card; the Chat page shows its name.
Assistant selectedAssistant = assistants[0];

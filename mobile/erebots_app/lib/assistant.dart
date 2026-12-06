// The assistants the user can choose from before signing in.
// Each assistant is a separate Erebots instance with its own server and its own Keycloak.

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

// The assistant the user chose. At the start it is the first one.
// The picker page changes it when the user taps a card; the Home and Chat pages show its name.
Assistant selectedAssistant = assistants[0];

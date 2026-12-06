import 'package:erebots_app/welcome_page.dart';
import 'package:material_ui/material_ui.dart';

import 'assistant.dart';
import 'auth.dart';

// The first page of the app: the user picks an assistant before signing in.
// Each assistant is a separate Erebots instance with its own Keycloak.
class AssistantPickerPage extends StatefulWidget {
  const AssistantPickerPage({super.key});

  @override
  State<AssistantPickerPage> createState() => _AssistantPickerPageState();
}

class _AssistantPickerPageState extends State<AssistantPickerPage> {
  // Colours for the letter circles, used in turn
  final List<Color> colors = const [
    Color(0xFF596C85),
    Color(0xFF2C6AA0),
    Color(0xFF6A5C85),
  ];

  // Opens the chosen assistant's Welcome page
  void openAssistant(Assistant assistant) {
    selectedAssistant = assistant;         // remember the choice
    manager = chooseManager(assistant);    // login will go to this assistant's Keycloak
    manager.init();                        // reads the discovery document
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const WelcomePage()),
    );
  }

  // Asks first, then removes the assistant from the list
  Future<void> deleteAssistant(Assistant assistant) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Remove ${assistant.name}?"),
        content: Text(
          "It is only removed from this app. Your account and chats on the server stay.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text("Remove", style: TextStyle(color: Color(0xFFBA1A1A))),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() {
        assistants.remove(assistant);
      });
    }
  }

  // Adding is not possible yet: the user would have to know the server and Keycloak addresses
  void showAddInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Coming soon"),
        content: Text("Adding assistants is under development."),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FE),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Spacer(flex: 2),

              // Logo, same as the Welcome page
              CircleAvatar(
                radius: 30,
                backgroundColor: const Color(0xFF596C85),
                foregroundColor: const Color(0xFFFFFFFF),
                child: Text("E", style: TextStyle(fontSize: 26)),
              ),
              SizedBox(height: 12),
              Text(
                "Choose your assistant",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 4),
              Text(
                "Each assistant has its own agents and its own account.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Color(0xFF4F5053)),
              ),
              SizedBox(height: 24),

              // Every assistant in the list gets a card
              if (assistants.isEmpty)
                Text(
                  "No assistants left.",
                  style: TextStyle(color: Color(0xFF4F5053)),
                ),

              for (var i = 0; i < assistants.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ListTile( // https://api.flutter.dev/flutter/material/ListTile-class.html
                    tileColor: const Color(0xFFFFFFFF),
                    shape: RoundedRectangleBorder(
                      side: const BorderSide(color: Color(0xFFC5C6CD)),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    leading: CircleAvatar(
                      backgroundColor: colors[i % colors.length], // next colour in turn
                      foregroundColor: const Color(0xFFFFFFFF),
                      child: Text(assistants[i].name[0]),         // first letter, e.g. "E"
                    ),
                    title: Text(assistants[i].name),
                    subtitle: Text(assistants[i].description),
                    trailing: IconButton( // https://api.flutter.dev/flutter/material/IconButton-class.html
                      icon: Icon(Icons.delete_outline), // Delete icon
                      tooltip: "Remove",
                      onPressed: () => deleteAssistant(assistants[i]),
                    ),
                    onTap: () => openAssistant(assistants[i]),
                  ),
                ),

              // + button: only shows a message for now
              OutlinedButton.icon(
                onPressed: showAddInfo,
                icon: Icon(Icons.add),
                label: Text("Add assistant"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1E2022),
                  side: const BorderSide(color: Color(0xFFC5C6CD)),
                  minimumSize: const Size(double.infinity, 44),
                ),
              ),

              Spacer(flex: 3),
            ],
          ),
        ),
      ),
    );
  }
}

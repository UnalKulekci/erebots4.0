import 'package:material_ui/material_ui.dart';

import 'settings_page.dart';

// The panel that slides in from the left (opened with ☰).
// There is no chat list yet: the backend keeps ONE chat history per user for now.
class MyChatsDrawer extends StatelessWidget {
  const MyChatsDrawer({super.key});

  // Closes the panel, then opens the given page
  void openPage(BuildContext context, Widget page) {
    Navigator.of(context).pop();
    Navigator.of(context).push(MaterialPageRoute(builder: (context) => page));
  }

  // https://stackoverflow.com/questions/62536438/how-to-show-a-popup-on-app-start-in-flutter
  // https://api.flutter.dev/flutter/material/showDialog.html
  // Tells the user that several chats are not possible yet
  void showNewChatInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Coming soon"),
        content: Text("Multiple chats are under development."),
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
    return Drawer(
      backgroundColor: const Color(0xFFF2F3FA),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text("Chats", style: TextStyle(fontSize: 22)),
            ),

            // New chat button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: OutlinedButton.icon(
                onPressed: () => showNewChatInfo(context),
                icon: Icon(Icons.add),
                label: Text("New chat"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1E2022),
                  side: const BorderSide(color: Color(0xFFC5C6CD)),
                  minimumSize: const Size(double.infinity, 44),
                ),
              ),
            ),

            SizedBox(height: 8),

            Spacer(), // pushes the user row to the bottom

            Divider(height: 1, color: Color(0xFFC5C6CD)),

            // Bottom: who is signed in + settings
            ListTile(
              leading: CircleAvatar(
                radius: 16,
                backgroundColor: const Color(0xFF596C85),
                foregroundColor: const Color(0xFFFFFFFF),
                child: Text("D"),
              ),
              title: Text("demo"), // Later: manager.currentUser
              trailing: IconButton(
                onPressed: () => openPage(context, const SettingsPage()),
                icon: Icon(Icons.settings_outlined),
                tooltip: "Settings",
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'chat_page.dart';
import 'settings_page.dart';

// Draft: the "My chats" panel that slides in from the left (opened with ☰).
// Fake chats only. Note: the backend keeps ONE chat history per user for now.
class MyChatsDrawer extends StatelessWidget {
  const MyChatsDrawer({super.key});

  // Closes the panel, then opens the given page
  void openPage(BuildContext context, Widget page) {
    Navigator.of(context).pop();
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => page),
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
              child: Text("My chats", style: TextStyle(fontSize: 22)),
            ),

            // New chat button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: OutlinedButton.icon(
                onPressed: () => openPage(context, const ChatPage()),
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

            // Chat list (fake). Later this comes from the chat history.
            ListTile(
              title: Text("Convert 70 kg to pounds"),
              onTap: () => openPage(context, const ChatPage()),
            ),
            ListTile(
              title: Text("Plan my week"),
              onTap: () => openPage(context, const ChatPage()),
            ),
            ListTile(
              title: Text("Explain OAuth simply"),
              onTap: () => openPage(context, const ChatPage()),
            ),
            ListTile(
              title: Text("Ideas for a weekend trip"),
              onTap: () => openPage(context, const ChatPage()),
            ),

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

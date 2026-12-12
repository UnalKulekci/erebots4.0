import 'package:material_ui/material_ui.dart';
import 'package:oidc/oidc.dart'; // OidcException

import 'assistant_picker_page.dart';
import 'auth.dart';

// Only Sign out works for now; the other items are placeholders.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FE),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8FE),
        title: Text("Settings", style: TextStyle(fontSize: 18)),
      ),

      body: ListView(
        children: [
          // ---------- Account ----------
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              "Account",
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF596C85)),
            ),
          ),
          ListTile(
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF596C85),
              foregroundColor: const Color(0xFFFFFFFF),
              child: Text("D"),
            ),
            title: Text("demo"),
            subtitle: Text("demo@erebots.local"),
          ),
          ListTile(
            leading: Icon(Icons.manage_accounts_outlined),
            title: Text("Manage account"),
            subtitle: Text("Opens Keycloak in the browser"),
            trailing: Icon(Icons.open_in_new, size: 18),
            onTap: () {}, 
          ),
          ListTile(
            leading: Icon(Icons.logout, color: Color(0xFFBA1A1A)),
            title: Text("Sign out", style: TextStyle(color: Color(0xFFBA1A1A))),
            onTap: () async {
              try {
                await manager.logout(); // 1) sign out at Keycloak
              } on OidcException {
                return;
              }

              // 2) Back to the assistant picker, closing every page on the way
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const AssistantPickerPage()),
                  (route) => false,
                );
              }
            },
          ),

          Divider(color: Color(0xFFC5C6CD)),

          // ---------- Appearance ----------
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              "Appearance",
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF596C85)),
            ),
          ),
          ListTile(
            title: Text("System"),
            trailing: Icon(Icons.check, color: Color(0xFF596C85)),
            onTap: () {},
          ),
          ListTile(
            title: Text("Light"),
            onTap: () {},
          ),
          ListTile(
            title: Text("Dark"),
            onTap: () {},
          ),

          Divider(color: Color(0xFFC5C6CD)),

          // ---------- About ----------
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              "About",
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF596C85)),
            ),
          ),
          ListTile(
            title: Text("Server"),
            subtitle: Text("https://app.erebots.local"),
          ),
          ListTile(
            title: Text("Version"),
            subtitle: Text("1.0.0"), 
          ),
        ],
      ),
    );
  }
}

import 'package:erebots_app/auth.dart';
import 'package:erebots_app/chat_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oidc/oidc.dart'; // OidcException

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  bool _waiting = false;

  @override
  Widget build(BuildContext context) {
    var scaffold = Scaffold(
        backgroundColor: const Color(0xFFF6F8FE), // https://fluttersensei.com/blog/change-scaffold-background-color-flutter#step-1-change-the-scaffold-background-color-using-backgroundcolor

        // Shows the ← back arrow by itself, because this page was opened with Navigator.push
        // from the assistant picker. The user can go back if they picked the wrong assistant.
        appBar: AppBar(
          backgroundColor: const Color(0xFFF6F8FE),
        ),

        body: Column(
          children: [
            Spacer(flex: 5),
            CircleAvatar( // https://stackoverflow.com/questions/67283270/how-to-put-text-in-a-circle-in-flutter
              radius: 36,
              backgroundColor: const Color(0xFF596C85),
              foregroundColor: const Color(0xFFFFFFFF),
              child: Text("E",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 32),
                        ),
            ),

            SizedBox(height: 16),
            
            Text(
              "E R E B O T S",
              style: TextStyle(fontSize: 28),
            ),

            SizedBox(height: 8),

            Text(
              "Ask anything. Specialist AI agents answer you live",
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF4F5053)),
            ),

            // https://docs.flutter.dev/ui/widgets/material  (Buttons: FilledButton, OutlinedButton)
            Spacer(flex : 2),
            
            // Sign in button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
              child: FilledButton(
                
                onPressed: _waiting ? null : () async { // null = the button is disabled (grey)
                  setState(() => _waiting = true);
                  try {
                    final user = await manager.loginAuthorizationCodeFlow();
                    if (user != null && context.mounted) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (context) => const ChatPage()),
                        (route) => false, // Remove all previous routes  https://medium.com/@aadi_252/mastering-flutter-navigation-a-complete-guide-to-navigator-push-types-and-methods-149e0e4652b5
                      );
                    }
                  } on OidcException {
                    // Timeout or the browser tab was closed: only turn the buttons back on
                  } finally {
                    if (mounted) setState(() => _waiting = false);
                  }
                },
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF596C85),
                  foregroundColor: const Color(0xFFFFFFFF),
                  minimumSize: const Size(double.infinity, 58), // w × h
                ),
                child: Text("Sign in"),
              ),
            ),
            
            // Create account button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
              child: OutlinedButton(
                
                onPressed: _waiting ? null : () async {
                  setState(() => _waiting = true);
                  try {
                    final user = await manager.loginAuthorizationCodeFlow(promptOverride: ['create']); 
                    if (user != null && context.mounted) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (context) => const ChatPage()),
                        (route) => false, // Remove all previous routes
                      );
                    }
                  } on OidcException {
                    // Timeout or the browser tab was closed: only turn the buttons back on
                  } finally {
                    if (mounted) setState(() => _waiting = false);
                  }
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1E2022),
                  side: const BorderSide(color: Color(0xFF75777D)),
                  minimumSize: const Size(double.infinity, 58),
                ),
                child: Text("Create account"),
              ),
            ),
            Text(
              "Secured by Keycloak",
              style: TextStyle(fontSize: 12, color: Color(0xFF4F5053)),
            ),
            SizedBox(height: 200),
          ],
        ),
      );
    return scaffold;
  }
}

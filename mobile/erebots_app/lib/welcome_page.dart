import 'package:erebots_app/auth.dart';
import 'package:erebots_app/chat_page.dart';
import 'package:material_ui/material_ui.dart';

import 'home_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    var scaffold = Scaffold(
        backgroundColor: const Color(0xFFF6F8FE), // https://fluttersensei.com/blog/change-scaffold-background-color-flutter#step-1-change-the-scaffold-background-color-using-backgroundcolor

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
            
            // Button-1
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
              child: FilledButton(
                
                onPressed: () async {
                  final user = await manager.loginAuthorizationCodeFlow(); // Await sayesinde login olana kadar bekleyecek olmasaydi direk homepage acilirdi
                  if(user != null) {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => const HomePage()),
                    );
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
            
            // Button- 2
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
              child: OutlinedButton(
                
                onPressed: () async {
                  final user = await manager.loginAuthorizationCodeFlow(promptOverride: ['create']); // Await sayesinde login olana kadar bekleyecek olmasaydi direk homepage acilirdi
                  if(user != null) {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => const HomePage()),
                    );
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
            SizedBox(height: 200), // space under the buttons
          ],
        ),
      );
    return scaffold;
  }
}

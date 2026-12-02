import 'package:erebots_app/welcome_page.dart';
import 'package:material_ui/material_ui.dart';

import 'assistant.dart';
import 'auth.dart';

// The first page of the app: the user picks an assistant before signing in.
// Each assistant is a separate Erebots instance with its own Keycloak realm.
class AssistantPickerPage extends StatelessWidget {
  const AssistantPickerPage({super.key});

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

              // First assistant: EREBOTS
              ListTile(
                tileColor: const Color(0xFFFFFFFF),
                shape: RoundedRectangleBorder(
                  side: const BorderSide(color: Color(0xFFC5C6CD)),
                  borderRadius: BorderRadius.circular(14),
                ),
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFF596C85), // this assistant's colour
                  foregroundColor: const Color(0xFFFFFFFF),
                  child: Text(assistants[0].name[0]),       // first letter: "E"
                ),
                title: Text(assistants[0].name),            // "Erebots"
                subtitle: Text(assistants[0].description),  // short description
                trailing: Icon(Icons.chevron_right),
                onTap: () {
                  selectedAssistant = assistants[0];      // remember the choice
                  manager = chooseManager(assistants[0]); // login will go to the erebots realm
                  manager.init();                         // reads the realm's discovery document
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const WelcomePage()),
                  );
                },
              ),

              SizedBox(height: 12),

              // Second assistant: PERSONAL
              ListTile(
                tileColor: const Color(0xFFFFFFFF),
                shape: RoundedRectangleBorder(
                  side: const BorderSide(color: Color(0xFFC5C6CD)),
                  borderRadius: BorderRadius.circular(14),
                ),
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFF2C6AA0), 
                  foregroundColor: const Color(0xFFFFFFFF),
                  child: Text(assistants[1].name[0]),       
                ),
                title: Text(assistants[1].name),            
                subtitle: Text(assistants[1].description),  
                trailing: Icon(Icons.chevron_right),
                onTap: () {
                  selectedAssistant = assistants[1];      
                  manager = chooseManager(assistants[1]); 
                  manager.init();                         
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const WelcomePage()),
                  );
                },
              ),

              // The other assistants can be added below..

              Spacer(flex: 3),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';


// TODO : Chat widget - https://medium.com/@ximya/tips-and-tricks-for-implementing-a-successful-chat-ui-in-flutter-190cd81bdc64
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FE),
      
      appBar: AppBar( // Test only: the AppBar shows a ← back arrow by itself, because Home was opened with Navigator.push
        backgroundColor: const Color(0xFFF6F8FE),
      ),
      body : Column(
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

          Spacer(flex: 3),

          Text(
            "What can we figure out today ?",
            style: TextStyle(fontSize: 25),
          ),

          SizedBox(height: 24),

          // Suggestions: Tapping one will send its text to the chat (after adding chat widget etc..)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 5),
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF4F5053),
                side: const BorderSide(color: Color(0xFFC5C6CD)),
                minimumSize: const Size(double.infinity, 44),
              ),
              child: Text("Convert 70 kg to pounds"),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 5),
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF4F5053),
                side: const BorderSide(color: Color(0xFFC5C6CD)),
                minimumSize: const Size(double.infinity, 44),
              ),
              child: Text("Plan my week"),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 5),
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF4F5053),
                side: const BorderSide(color: Color(0xFFC5C6CD)),
                minimumSize: const Size(double.infinity, 44),
              ),
              child: Text("Explain OAuth simply"),
            ),
          ),

          Spacer(flex: 5),
        ],
      ),
    );
  }
}

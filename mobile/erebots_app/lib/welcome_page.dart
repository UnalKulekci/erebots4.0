import 'package:material_ui/material_ui.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: const Color(0xFFF6F8FE), // https://fluttersensei.com/blog/change-scaffold-background-color-flutter#step-1-change-the-scaffold-background-color-using-backgroundcolor

        body: Column(
          mainAxisAlignment: MainAxisAlignment.center, // To align texts
          children: [
            CircleAvatar( // https://stackoverflow.com/questions/67283270/how-to-put-text-in-a-circle-in-flutter
              radius: 20,
              backgroundColor: const Color(0xFF596C85),
              foregroundColor: const Color(0xFFFFFFFF),
              child: Text("E"),
            ),
            Text("E R E B O T S"),
            Text("Ask anything. Specialist AI agents answer you live :) "),
            // In the wireframe these two are buttons, not text fields.
            // https://docs.flutter.dev/ui/widgets/material  (Buttons: FilledButton, OutlinedButton)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
              child: FilledButton(
                onPressed: () {},
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF596C85),
                  foregroundColor: const Color(0xFFFFFFFF),
                  minimumSize: const Size(double.infinity, 58), // w × h
                ),
                child: Text("Sign in"),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
              child: OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1E2022),
                  side: const BorderSide(color: Color(0xFF75777D)),
                  minimumSize: const Size(double.infinity, 58),
                ),
                child: Text("Create account"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

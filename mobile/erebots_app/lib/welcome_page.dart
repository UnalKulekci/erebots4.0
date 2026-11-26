import 'package:material_ui/material_ui.dart';

class MyApp extends StatelessWidget {

  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      home : Scaffold(
        backgroundColor: Colors.blue, // https://fluttersensei.com/blog/change-scaffold-background-color-flutter#step-1-change-the-scaffold-background-color-using-backgroundcolor
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center, // To align texts
          children: [
          Text("E R E B O T S"),
          Text("Ask anything. Specialist AI agents answer you live :) ")
        ],),
      )
    );

  }


}
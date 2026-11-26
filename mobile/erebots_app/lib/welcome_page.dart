import 'package:material_ui/material_ui.dart';

class MyApp extends StatelessWidget {

  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      home : Scaffold(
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
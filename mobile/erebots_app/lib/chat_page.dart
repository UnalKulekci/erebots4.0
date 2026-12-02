import 'package:material_ui/material_ui.dart';

import 'assistant.dart';

//TODO ::  This page will update later for SSE. Currently, this is just for demonstration purposes
class ChatPage extends StatelessWidget {
  const ChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FE),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8FE),
        title: Text("${selectedAssistant.name} · New chat", style: TextStyle(fontSize: 18)), // e.g. "Personal · New chat"
        bottom: PreferredSize( // divider under the app bar
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFC5C6CD)),
        ),
      ),

      body: Column(
        children: [
          // Messages
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // User message: bubble on the right
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 280),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDBE8FC),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text("Convert 70 kg to pounds"),
                  ),
                ),

                SizedBox(height: 20),

                // Agent answer: plain text with the agent name above it
                Text(
                  "conversion agent",
                  style: TextStyle(fontSize: 12, color: Color(0xFF4F5053)),
                ),
                SizedBox(height: 4),
                Text("70 kg = 154.324 lb"),
              ],
            ),
          ),

          Divider(height: 1, color: Color(0xFFC5C6CD)), // divider above the input bar

          // Input bar
          SafeArea( // keeps the input bar above the phone's bottom bar
            top: false,
            child: Container(
              color: const Color(0xFFFFFFFF),
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: "Ask your agents…",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {}, // Later: send the message to POST /api/chat/stream
                    icon: Icon(Icons.send),
                    color: const Color(0xFF596C85),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

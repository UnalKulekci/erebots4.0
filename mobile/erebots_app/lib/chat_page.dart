import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:oidc/oidc.dart'; // OidcException

import 'assistant.dart';
import 'assistant_picker_page.dart';
import 'auth.dart';
import 'my_chats_drawer.dart';

// Chat page: sends the message with POST /api/chat/stream and shows the answer token by token as the SSE events arrive.
class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final controller = TextEditingController(); // text in the input bar

  // Every message on the screen.
  // role: 'user' or 'agent', agent: the agent name, text: the message text
  final List<Map<String, String>> messages = [];

  bool waiting = false; // true while an answer is streaming

  // Runs once, when the page opens: load the old messages
  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  // Loads the old messages with GET /api/chat/history and shows them on the screen (like loadHistory() in examples/web/index.html)
  Future<void> loadHistory() async {
    // 1. Get the token
    final user = manager.currentUser;
    if (user == null) {
      print('No user: sign in first.');
      return;
    }
    final token = user.token.accessToken;
    if (token == null) {
      print('No access token.');
      return;
    }

    // 2. Ask the server for the old messages
    final http.Response response;
    try {
      response = await http.get(
        Uri.parse('${selectedAssistant.url}/api/chat/history'),
        headers: {'Authorization': 'Bearer $token'},
      );
    } catch (e) {
      print('Could not reach the server: $e');
      return;
    }

    // 3. Check the status code: it should be 200
    if (response.statusCode != 200) {
      print('History error: ${response.statusCode}');
      return;
    }

    // 4. Turn the JSON text into a Map
    // e.g. {"history": [{"role": "user", "content": "Hi"}, ...], "persisted": true}
    final data = jsonDecode(response.body);
    print('History: ${data['history'].length} messages, persisted: ${data['persisted']}');

    // The user may have left the page while we were waiting
    if (!mounted) return;

    // 5. Add every message to the list and redraw the screen
    setState(() {
      for (final m in data['history']) {
        // only text messages can be shown
        if (m['content'] is String) {
          var role = 'agent'; // "assistant" on the server is "agent" here
          if (m['role'] == 'user') {
            role = 'user';
          }
          // the server does not keep the agent name, so it stays empty
          messages.add({'role': role, 'agent': '', 'text': m['content']});
        }
      }
    });
  }

  Future<void> sendMessage(String message) async {
    // 1. Get the token (from the Keycloak login)
    final user = manager.currentUser;
    if (user == null) {
      print('No token: sign in first.');
      return;
    }
    final token = user.token.accessToken;
    if (token == null) {
      print('No access token in the login result.');
      return;
    }

    // 2. Show the user's message and an empty answer under it
    setState(() {
      messages.add({'role': 'user', 'agent': '', 'text': message});
      messages.add({'role': 'agent', 'agent': '', 'text': ''});
      waiting = true;
    });

    // 3. Prepare the request
    final request = http.Request(
      'POST',
      Uri.parse('${selectedAssistant.url}/api/chat/stream'),
    );
    request.headers['Authorization'] = 'Bearer $token';
    request.headers['Content-Type'] = 'application/json';
    request.body = jsonEncode({'message': message});

    // 4. Send it and wait for the first part of the response (the status code)
    final client = http.Client();
    final http.StreamedResponse response;
    try {
      response = await client.send(request);
    } catch (e) {
      print('Could not reach the server: $e');
      setState(() {
        messages.last['text'] = 'Could not reach the server.';
        waiting = false;
      });
      client.close();
      return;
    }

    if (response.statusCode != 200) {
      final error = await response.stream.bytesToString();
      switch (response.statusCode) {
        case 401:
          print('401: Not signed in. The token is missing or has expired.');
        case 400:
          print('400: The body is not JSON.');
        case 413:
          print('413: The message is too large.');
        case 422:
          print('422: The body has a wrong or extra field.');
        default:
          print('${response.statusCode}: Unexpected error.');
      }
      print('Server response: $error');
      setState(() {
        messages.last['text'] = 'Error ${response.statusCode}';
        waiting = false;
      });
      client.close();
      return;
    }

    // 5. Read the stream line by line
    var event = '';
    await for (final line
        in response.stream
            .transform(utf8.decoder)
            .transform(const LineSplitter())) {
      if (line.startsWith('event: ')) {
        event = line.substring('event: '.length);
      }
      if (line.startsWith('data: ')) {
        final data = jsonDecode(line.substring('data: '.length));

        if (event == 'routing') {
          // which agent answers, e.g. "conversion"
          setState(() {
            messages.last['agent'] = data['data']['target'];
          });
        }
        if (event == 'token') {
          // one piece of the answer: add it to the end of the text
          setState(() {
            messages.last['text'] = messages.last['text']! + data['text'];
          });
        }
        if (event == 'final') {
          // the whole answer: only needed when no token came
          if (messages.last['text'] == '') {
            setState(() {
              messages.last['text'] = data['text'];
            });
          }
        }
        if (event == 'error') {
          setState(() {
            messages.last['text'] = 'Error: ${data['text']}';
          });
        }
        if (event == 'done') {
          print('Stream finished.');
        }
      }
    }

    // 6. The stream has ended (done arrived, the connection closed)
    client.close();
    setState(() {
      waiting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FE),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8FE),
        title: Text(
          selectedAssistant.name,
          style: TextStyle(fontSize: 18),
        ), // e.g. "Personal"
        // Buttons on the right side of the app bar
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: Color(0xFFBA1A1A)),
            tooltip: "Sign out",
            onPressed: () async {
              try {
                await manager.logout();
              } on OidcException {
                return;
              }

              // Back to the assistant picker, closing every page on the way
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => const AssistantPickerPage(),
                  ),
                  (route) => false,
                );
              }
            },
          ),
        ],

        bottom: PreferredSize(
          // divider under the app bar
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFC5C6CD)),
        ),
      ),

      drawer: const MyChatsDrawer(), // "My chats" panel

      body: Column(
        children: [
          // Messages
          if (messages.isEmpty)
            // No messages yet: show a greeting in the middle
            Expanded(
              child: Center(
                child: Text(
                  "What can we figure out today?",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 25),
                ),
              ),
            )
          else
            Expanded(
              // https://api.flutter.dev/flutter/widgets/Expanded-class.html
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final m in messages)
                    if (m['role'] == 'user')
                      // User message: bubble on the right
                      Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            constraints: const BoxConstraints(maxWidth: 280),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDBE8FC),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Text(m['text']!),
                          ),
                        ),
                      )
                    else
                      // Agent answer: plain text with the agent name above it
                      Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              m['agent'] == ''
                                  ? "agent"
                                  : "${m['agent']} agent",
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF4F5053),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(m['text'] == '' ? "Thinking…" : m['text']!),
                          ],
                        ),
                      ),
                ],
              ),
            ),

          Divider(
            height: 1,
            color: Color(0xFFC5C6CD),
          ), // divider above the input bar
          // Input bar
          SafeArea(
            // keeps the input bar above the phone's bottom bar
            top: false,
            child: Container(
              color: const Color(0xFFFFFFFF),
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      decoration: InputDecoration(
                        hintText: "Ask your agents…",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    // while an answer is streaming the button is off (null = disabled)
                    onPressed: waiting
                        ? null
                        : () {
                            final text = controller.text.trim();
                            if (text == '') return; // nothing typed
                            controller.clear();
                            sendMessage(text);
                          },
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

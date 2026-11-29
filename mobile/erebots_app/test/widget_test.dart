import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:erebots_app/welcome_page.dart';

void main() {
  testWidgets('Welcome page shows the app name and tagline', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: WelcomePage()));

    expect(find.text("E R E B O T S"), findsOneWidget);
    expect(find.text("Ask anything. Specialist AI agents answer you live"), findsOneWidget);
  });
}
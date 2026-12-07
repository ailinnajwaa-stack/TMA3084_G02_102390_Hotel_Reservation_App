import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:hotel_reservation_app/gemini_assistant_page.dart';
import 'package:hotel_reservation_app/services/gemini_service.dart';

class _FakeGeminiService implements GeminiService {
  @override
  Future<String> askHotelAssistant(String question) async {
    return 'Concierge reply: $question';
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Integration test runs on Android emulator', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GeminiAssistantPage(service: _FakeGeminiService()),
      ),
    );

    await tester.enterText(find.byType(TextField), 'Check-in time?');
    await tester.tap(find.text('Ask Gemini'));
    await tester.pumpAndSettle();

    expect(find.text('Concierge reply: Check-in time?'), findsOneWidget);
  });
}
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/gemini_assistant_page.dart';
import 'package:hotel_reservation_app/services/gemini_service.dart';

class FakeGeminiService implements GeminiService {
  final bool shouldThrow;
  FakeGeminiService({this.shouldThrow = false});

  @override
  Future<String> askHotelAssistant(String question) async {
    if (shouldThrow) throw Exception('Network error');
    return 'Mock hotel reply for: $question';
  }
}

void main() {
  testWidgets('GeminiAssistantPage sends question and shows reply', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GeminiAssistantPage(service: FakeGeminiService()),
      ),
    );

    await tester.tap(find.text('Ask Gemini'));
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'Pool hours?');
    await tester.tap(find.text('Ask Gemini'));
    await tester.pumpAndSettle();

    expect(find.text('Mock hotel reply for: Pool hours?'), findsOneWidget);
  });

  testWidgets('GeminiAssistantPage displays error when service fails', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GeminiAssistantPage(service: FakeGeminiService(shouldThrow: true)),
      ),
    );

    await tester.enterText(find.byType(TextField), 'Wifi password?');
    await tester.tap(find.text('Ask Gemini'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Error:'), findsOneWidget);
  });
}
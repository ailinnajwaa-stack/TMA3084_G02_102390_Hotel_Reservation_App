import 'package:firebase_ai/firebase_ai.dart';

class GeminiService {
  late final GenerativeModel _model;

  GeminiService() {
    _model = FirebaseAI.googleAI().generativeModel(
      model: 'gemini-3.5-flash-lite',
    );
  }

  Future<String> askHotelAssistant(String question) async {
    final response = await _model.generateContent([
      Content.text(
        'You are a helpful hotel concierge assistant. Answer clearly and concisely:\n$question',
      ),
    ]);
    return response.text ?? 'No response received from Gemini.';
  }
}
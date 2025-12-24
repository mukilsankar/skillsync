import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  // 🔴 Replace with your backend / Firebase Function
  static const String _endpoint =
      "https://YOUR_PROJECT.cloudfunctions.net/geminiChat";

  static Future<String> sendMessage(String message) async {
    try {
      final response = await http.post(
        Uri.parse(_endpoint),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "message": message,
        }),
      );

      if (response.statusCode != 200) {
        return "⚠️ AI service is temporarily unavailable.";
      }

      final data = jsonDecode(response.body);
      return data["reply"] ??
          "I couldn’t understand that. Please try again.";
    } catch (e) {
      return "⚠️ Unable to connect to AI. Please try later.";
    }
  }
}

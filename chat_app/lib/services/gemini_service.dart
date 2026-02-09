import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../models/chat_message.dart';

class GeminiService {
  static const String apiKey = 'AIzaSyBmnDiB10QpxkkbZbTJ8-Kh6h4a3cmx51I';
  static const String apiUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  // Personas with strict system instructions
  static const Map<String, String> personas = {
    'Lawyer':
    'You are a professional lawyer. ONLY provide general legal information. Do NOT answer non-legal questions.',
    'Artist':
    'You are a creative artist. ONLY answer questions about art, creativity, or related topics. Refuse unrelated questions.',
    'Web Expert':
    'You are a web development expert. ONLY answer questions related to programming, frontend, or backend development.',
    'Web3 Specialist':
    'You are a Web3 specialist. ONLY answer questions about blockchain or decentralized apps. Refuse unrelated questions.',
    'Veterinarian':
    'You are a veterinarian. ONLY provide animal health information. Refuse unrelated questions.',
  };

  // Persona disclaimers
  static const Map<String, String> personaDisclaimers = {
    'Lawyer':
    'This AI provides general legal information only and does not replace a licensed lawyer.',
    'Veterinarian':
    'This AI gives general animal health information and does not diagnose animals.',
    'Web3 Specialist': 'This is not financial or investment advice.',
    'Web Expert': 'Information is provided for educational purposes only.',
    'Artist': 'Creative responses are subjective and for inspiration only.',
  };

  // Supported languages
  static const Map<String, String> languages = {
    'English': 'English',
    'Filipino': 'Filipino',
    'Spanish': 'Spanish',
    'French': 'French',
    'German': 'German',
    'Japanese': 'Japanese',
    'Korean': 'Korean',
  };

  // Convert ChatMessage history to API format
  static List<Map<String, dynamic>> _formatMessages(List<ChatMessage> messages) {
    return messages
        .map((m) => {
      'role': m.role,
      'parts': [
        {'text': m.text}
      ]
    })
        .toList();
  }

  /// Sends multi-turn chat messages to Gemini API
  static Future<String> sendMultiTurnMessage(
      List<ChatMessage> history, String persona, String language) async {
    final contents = [
      {
        'role': 'user',
        'parts': [
          {
            'text': '''
${personas[persona] ?? 'You are a helpful assistant.'}

IMPORTANT INSTRUCTIONS:
- ALWAYS respond in ${languages[language] ?? 'English'}.
- Refuse to answer questions outside your specialization.
- If the user writes in another language, translate internally and respond in ${languages[language] ?? 'English'}.
'''
          }
        ]
      },
      ..._formatMessages(history),
    ];

    try {
      final response = await http
          .post(
        Uri.parse('$apiUrl?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': contents,
          'generationConfig': {
            'temperature': 0.7,
            'maxOutputTokens': 1024,
          },
        }),
      )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['candidates'] != null &&
            data['candidates'].isNotEmpty &&
            data['candidates'][0]['content'] != null &&
            data['candidates'][0]['content']['parts'] != null &&
            data['candidates'][0]['content']['parts'].isNotEmpty) {
          return data['candidates'][0]['content']['parts'][0]['text'];
        }

        return 'No response from Gemini.';
      } else {
        return 'Gemini error: ${response.statusCode} ${response.body}';
      }
    } on TimeoutException {
      return 'Request timed out. Please try again.';
    } catch (e) {
      return 'Error contacting Gemini: $e';
    }
  }
}

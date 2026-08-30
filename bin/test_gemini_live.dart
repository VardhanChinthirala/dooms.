import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

void main() async {
  final apiKey = Platform.environment['GEMINI_API_KEY'] ?? const String.fromEnvironment('GEMINI_API_KEY');
  if (apiKey.isEmpty) {
    print('Error: GEMINI_API_KEY environment variable is not set.');
    print('Usage:');
    print('  export GEMINI_API_KEY=your_key  # or on Windows: \$env:GEMINI_API_KEY="your_key"');
    print('  dart bin/test_gemini_live.dart');
    return;
  }
  const model = 'gemini-3.7-flash';
  final url = Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$apiKey');

  print('Testing Gemini API endpoint: $url');

  final payload = {
    'contents': [
      {
        'role': 'user',
        'parts': [
          {'text': 'How can I increase my monthly income with high-ticket services?'}
        ]
      }
    ],
    'generationConfig': {
      'temperature': 0.7
    }
  };

  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );

    print('HTTP Status Code: ${response.statusCode}');
    print('Response Body: ${response.body.substring(0, response.body.length > 500 ? 500 : response.body.length)}...');
  } catch (e) {
    print('Error: $e');
  }
}

import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:dooms_app/core/constants/app_constants.dart';

void main() {
  test('Test gemini-3.5-flash', () async {
    const apiKey = AppConstants.geminiApiKey;
    if (apiKey.isEmpty) {
      print('Skipping live api diagnosis test: GEMINI_API_KEY is not configured.');
      return;
    }
    final url = Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash:generateContent?key=$apiKey');
    
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {'parts': [{'text': 'Hello'}]}
        ]
      }),
    ).timeout(const Duration(seconds: 10));

    print('gemini-3.5-flash STATUS: ${response.statusCode}');
    print('RAW BODY: ${response.body}');
  });
}

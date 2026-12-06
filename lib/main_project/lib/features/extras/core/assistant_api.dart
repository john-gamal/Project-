import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'assistant_responder.dart';

class AssistantApi {
  static const _envUrl = String.fromEnvironment('ASSISTANT_URL');

  //  localhost | Android emulator: 10.0.2.2 الجهاز الافتراضي للمحاكي | iOS simulator: localhost
  static String get baseUrl => _envUrl.isNotEmpty
      ? _envUrl
      : (kIsWeb ? 'http://localhost:8000' : 'http://10.0.2.2:8000');

  static Future<ChatMessage> ask(
    String question, {
    required List<String> allergies,
    required List<String> conditions,
  }) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl/ask'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'question': question,
            'allergies': allergies,
            'conditions': conditions,
          }),
        )
        .timeout(const Duration(seconds: 40));
    if (res.statusCode != 200) {
      throw Exception('Assistant error ${res.statusCode}');
    }
    final j = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final kind = ReplyKind.values
        .firstWhere((k) => k.name == j['kind'], orElse: () => ReplyKind.answer);
    return ChatMessage.assistant(
      (j['text'] ?? '').toString(),
      kind: kind,
      sources: List<String>.from(j['sources'] ?? const []),
      recordNote: j['recordNote'] as String?,
    );
  }
}

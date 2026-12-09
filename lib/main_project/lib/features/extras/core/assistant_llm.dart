import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'assistant_responder.dart';
import 'package:flutter/foundation.dart';

class AssistantLlm {
  static const String _url =
      'https://carevault-ai.fivecoreteam526.workers.dev/chat';

  static Future<ChatMessage> ask(
    String question, {
    required List<String> allergies,
    required List<String> conditions,
  }) async {
    // Check Firebase authentication
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Please sign in first.');
    }

    final token = await user.getIdToken();

    if (token == null || token.isEmpty) {
      throw Exception('Invalid authentication session.');
    }

    // Send question to Cloudflare Backend
    final response = await http
        .post(
          Uri.parse(_url),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'message': question.trim(),
          }),
        )
        .timeout(const Duration(seconds: 60));

    // Handle backend errors
    if (response.statusCode == 401) {
      throw Exception(
        'Your session has expired. Please sign in again.',
      );
    }

    if (response.statusCode == 429) {
      throw Exception(
        'Too many requests. Please try again later.',
      );
    }

    if (response.statusCode != 200) {
      throw Exception(
        'AI Backend Error: ${response.statusCode}',
      );
    }

    // Decode backend response
    final result = jsonDecode(response.body) as Map<String, dynamic>;

    final reply = result['reply'];

    final data = reply is String
        ? jsonDecode(reply) as Map<String, dynamic>
        : Map<String, dynamic>.from(reply as Map);

    // Validate answer type
    var kindName = (data['kind'] ?? 'lowConfidence').toString();

    if (!{
      'answer',
      'outOfScope',
      'lowConfidence',
    }.contains(kindName)) {
      kindName = 'lowConfidence';
    }

    final kind = ReplyKind.values.firstWhere(
      (k) => k.name == kindName,
      orElse: () => ReplyKind.lowConfidence,
    );

    final sources = <String>[];

    String? note;

    if (kind == ReplyKind.answer) {
      final q = question.toLowerCase();

      final hit = allergies
          .where(
            (a) => q.contains(
              a.split(' (').first.toLowerCase(),
            ),
          )
          .toList();

      if (hit.isNotEmpty) {
        note = 'Your record lists: ${hit.join(', ')}';
      }
    }

    final answer = (data['text'] ?? '').toString().trim();

    if (answer.isEmpty) {
      throw Exception('No answer generated.');
    }

    return ChatMessage.assistant(
      answer,
      kind: kind,
      sources: sources,
      recordNote: note,
    );
  }
}

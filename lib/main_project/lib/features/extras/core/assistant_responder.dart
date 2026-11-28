enum ReplyKind { answer, outOfScope, emergency, error, lowConfidence }

class ChatMessage {
  final bool isUser;
  final String text;
  final ReplyKind kind;
  final List<String> sources;
  final String? recordNote;
  bool? helpful;
  bool resolved = false;

  ChatMessage.user(this.text)
      : isUser = true,
        kind = ReplyKind.answer,
        sources = const [],
        recordNote = null;

  ChatMessage.assistant(
    this.text, {
    required this.kind,
    this.sources = const [],
    this.recordNote,
  }) : isUser = false;

  Map<String, dynamic> toJson() => {
        'isUser': isUser,
        'text': text,
        'kind': kind.name,
        'sources': sources,
        'recordNote': recordNote,
        'helpful': helpful,
        'resolved': resolved,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final text = (json['text'] ?? '').toString();
    final kindName = (json['kind'] ?? 'answer').toString();
    final kind = ReplyKind.values
        .firstWhere((k) => k.name == kindName, orElse: () => ReplyKind.answer);
    final message = json['isUser'] == true
        ? ChatMessage.user(text)
        : ChatMessage.assistant(text,
            kind: kind,
            sources: List<String>.from(json['sources'] ?? const []),
            recordNote: json['recordNote']?.toString());
    message.helpful = json['helpful'] as bool?;
    message.resolved = json['resolved'] == true;
    return message;
  }
}

class AssistantResponder {
  static bool _has(String t, List<String> keys) => keys.any(t.contains);

  static ChatMessage lowConfidenceReply() => ChatMessage.assistant(
        "I'm not confident about this one. I could not find reliable "
        'guidance, so please check with a pharmacist or doctor.',
        kind: ReplyKind.lowConfidence,
      );

  static ChatMessage reply(String question,
      {List<String> allergies = const [], List<String> conditions = const []}) {
    final t = question.toLowerCase();

    if (_has(
        t, ['breath', 'throat', 'swelling', 'swollen', 'anaphyla', 'faint'])) {
      return ChatMessage.assistant('This may be an emergency',
          kind: ReplyKind.emergency);
    }
    if (_has(t, ['penicillin', 'antibiotic'])) {
      return ChatMessage.assistant(
        'Some people with a penicillin allergy can safely use other '
        'antibiotic families, but it depends on the type of reaction. '
        'A clinician should confirm before any new antibiotic.',
        kind: ReplyKind.answer,
        sources: const ['NICE guideline', 'WHO list'],
        recordNote: allergies.any((a) => a.toLowerCase().contains('penicillin'))
            ? 'Penicillin appears in your recorded allergies'
            : null,
      );
    }
    if (_has(t, ['ibuprofen', 'asthma'])) {
      return ChatMessage.assistant(
        'Ibuprofen and similar pain relievers can trigger breathing problems '
        'in some people with asthma. Check with your doctor or pharmacist '
        'before taking it.',
        kind: ReplyKind.answer,
        sources: const ['NICE guideline'],
        recordNote: conditions.any((c) => c.toLowerCase().contains('asthma'))
            ? 'Asthma appears in your recorded conditions'
            : null,
      );
    }
    if (_has(t, ['cross-react', 'cross react'])) {
      return ChatMessage.assistant(
        'Cross-reactivity happens when the immune system reacts to a similar '
        'protein in a different substance. For example, some people allergic '
        'to birch pollen also react to apples.',
        kind: ReplyKind.answer,
        sources: const ['NICE guideline'],
      );
    }
    if (_has(t, ['my allergies'])) {
      return ChatMessage.assistant(
        allergies.isEmpty
            ? 'No allergies have been added to your medical record yet.'
            : 'Your recorded allergies: ${allergies.join(', ')}.',
        kind: ReplyKind.answer,
        recordNote: 'From your medical record',
      );
    }
    if (_has(t, ['medicine safety'])) {
      return ChatMessage.assistant(
        'Check any new medicine against your recorded allergies, take only '
        'the prescribed dose, and ask a pharmacist before combining medicines '
        'or supplements.',
        kind: ReplyKind.answer,
        sources: const ['WHO list'],
      );
    }
    if (_has(t, ['signs of', 'symptom', 'food allergy'])) {
      return ChatMessage.assistant(
        'Common signs of a food allergy include hives, itching, swelling of '
        'the lips or face, vomiting and stomach pain, usually within minutes '
        'to two hours of eating. Difficulty breathing is severe and needs '
        'emergency care.',
        kind: ReplyKind.answer,
        sources: const ['NICE guideline', 'WHO list'],
      );
    }
    if (_has(t, [
      'allerg',
      'reaction',
      'medic',
      'supplement',
      'drug',
      'pill',
      'vitamin'
    ])) {
      return ChatMessage.assistant("Couldn't generate an answer",
          kind: ReplyKind.error);
    }
    return ChatMessage.assistant(
      'That is outside what I can help with. I focus on allergies, '
      'reactions and medication safety.',
      kind: ReplyKind.outOfScope,
    );
  }
}

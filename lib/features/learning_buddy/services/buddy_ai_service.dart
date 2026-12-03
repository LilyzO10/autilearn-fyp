import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/buddy_kind.dart';

String _persona(BuddyKind buddy) =>
    buddy == BuddyKind.rexy ? 'Rexy' : 'Bleep';

/// Everything the buddy says goes through this interface. The app ships with
/// [RuleBasedBuddyAI], which needs no key and no network, so every demo works
/// offline. [HttpBuddyAI] is a drop-in replacement for a real model.
abstract class BuddyAIService {
  Future<String> introduceLesson({
    required BuddyKind buddy,
    required String lessonTitle,
    required String goal,
  });

  Future<String> celebrateWin({
    required BuddyKind buddy,
    required String context,
  });

  Future<String> giveHint({
    required BuddyKind buddy,
    required String questionContext,
    required int attemptCount,
  });

  Future<String> explainStepByStep({
    required BuddyKind buddy,
    required String questionContext,
    required String wrongAnswer,
  });
}

/// Offline, rule-based lines. Two sentences at most, literal words only, and
/// the same sentence pattern every time so the child can predict it.
class RuleBasedBuddyAI implements BuddyAIService {
  const RuleBasedBuddyAI();

  @override
  Future<String> introduceLesson({
    required BuddyKind buddy,
    required String lessonTitle,
    required String goal,
  }) async {
    // Short, fixed lines: every one of them has a recorded clip, so the
    // buddy never falls back to the device voice.
    return buddy == BuddyKind.bleep
        ? "Let's start. One step at a time."
        : "Let's start. I will help you.";
  }

  @override
  Future<String> celebrateWin({
    required BuddyKind buddy,
    required String context,
  }) async {
    return buddy == BuddyKind.bleep ? 'Well done!' : 'Good job!';
  }

  @override
  Future<String> giveHint({
    required BuddyKind buddy,
    required String questionContext,
    required int attemptCount,
  }) async {
    return buddy == BuddyKind.bleep
        ? 'First, count. Then choose.'
        : 'Look here. Count slowly.';
  }

  @override
  Future<String> explainStepByStep({
    required BuddyKind buddy,
    required String questionContext,
    required String wrongAnswer,
  }) async {
    return buddy == BuddyKind.bleep
        ? 'Step one. Count. Step two. Choose.'
        : 'First, count. Then choose.';
  }
}

/// Optional online implementation. The request is a plain OpenAI-compatible
/// chat completion, so it works with OpenAI, DeepSeek, Groq, Ollama and most
/// gateways by changing [baseUrl] and [model].
///
/// Nothing in the app constructs this by default. To use it:
///
/// ```dart
/// BuddyController.instance.ai = HttpBuddyAI(
///   apiKey: const String.fromEnvironment('BUDDY_API_KEY'),
///   baseUrl: const String.fromEnvironment('BUDDY_BASE_URL',
///       defaultValue: 'https://api.openai.com/v1'),
///   model: const String.fromEnvironment('BUDDY_MODEL',
///       defaultValue: 'gpt-4o-mini'),
/// );
/// ```
///
/// If the key is empty, the request fails fast and the buddy quietly falls
/// back to [RuleBasedBuddyAI], so a demo never depends on the network.
class HttpBuddyAI implements BuddyAIService {
  HttpBuddyAI({
    required this.apiKey,
    this.baseUrl = 'https://api.openai.com/v1',
    this.model = 'gpt-4o-mini',
    http.Client? client,
    this.timeout = const Duration(seconds: 12),
  }) : _client = client ?? http.Client();

  final String apiKey;
  final String baseUrl;
  final String model;
  final Duration timeout;
  final http.Client _client;
  final RuleBasedBuddyAI _fallback = const RuleBasedBuddyAI();

  static const String systemPrompt = '''
You are a calm learning companion inside an app for autistic children aged 4-6.
Rules you must never break:
1. Use literal, everyday English. No idioms, sarcasm, metaphors or jokes.
2. At most two short sentences and 25 words in total.
3. Never say wrong, bad, no, again, or hurry. Never criticise the child.
4. Give one clear action at a time, in the order the child should do it.
5. Use the present tense and the same phrasing every time.
6. No exclamation marks, no emoji, no questions.
7. For a hint or explanation, describe what to do with the objects on screen.
8. If you are unsure, say one short supportive sentence about looking at the screen.
''';

  Future<String> _complete(String userPrompt, BuddyKind buddy) async {
    if (apiKey.trim().isEmpty) return '';
    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl/chat/completions'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $apiKey',
            },
            body: jsonEncode({
              'model': model,
              'temperature': 0.4,
              'max_tokens': 90,
              'messages': [
                {
                  'role': 'system',
                  'content': '$systemPrompt\nYour name is ${_persona(buddy)}.',
                },
                {'role': 'user', 'content': userPrompt},
              ],
            }),
          )
          .timeout(timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) return '';
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final choices = body['choices'];
      if (choices is! List || choices.isEmpty) return '';
      final message = (choices.first as Map<String, dynamic>)['message'];
      final content = message is Map ? message['content'] : null;
      return content is String ? _sanitise(content) : '';
    } catch (_) {
      return '';
    }
  }

  /// Keeps the voice calm even when a model ignores the prompt.
  String _sanitise(String text) {
    var clean = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    clean = clean.replaceAll('!', '.');
    final sentences = clean
        .split(RegExp(r'(?<=\.)\s+'))
        .where((s) => s.trim().isNotEmpty)
        .take(2)
        .join(' ');
    final words = sentences.split(' ');
    return words.length <= 30 ? sentences : '${words.take(30).join(' ')}.';
  }

  @override
  Future<String> introduceLesson({
    required BuddyKind buddy,
    required String lessonTitle,
    required String goal,
  }) async {
    final text = await _complete(
        'Introduce the lesson "$lessonTitle". The goal is: $goal', buddy);
    return text.isEmpty
        ? _fallback.introduceLesson(
            buddy: buddy, lessonTitle: lessonTitle, goal: goal)
        : text;
  }

  @override
  Future<String> celebrateWin({
    required BuddyKind buddy,
    required String context,
  }) async {
    final text = await _complete(
        'The child finished something correctly. Say one calm sentence about '
        'what they did: $context',
        buddy);
    return text.isEmpty
        ? _fallback.celebrateWin(buddy: buddy, context: context)
        : text;
  }

  @override
  Future<String> giveHint({
    required BuddyKind buddy,
    required String questionContext,
    required int attemptCount,
  }) async {
    final text = await _complete(
        'Give one hint for this task: $questionContext. '
        'This is hint attempt $attemptCount.',
        buddy);
    return text.isEmpty
        ? _fallback.giveHint(
            buddy: buddy,
            questionContext: questionContext,
            attemptCount: attemptCount)
        : text;
  }

  @override
  Future<String> explainStepByStep({
    required BuddyKind buddy,
    required String questionContext,
    required String wrongAnswer,
  }) async {
    final text = await _complete(
        'The child chose "$wrongAnswer" for this task: $questionContext. '
        'Give two short numbered steps to find the answer.',
        buddy);
    return text.isEmpty
        ? _fallback.explainStepByStep(
            buddy: buddy,
            questionContext: questionContext,
            wrongAnswer: wrongAnswer)
        : text;
  }

  void dispose() => _client.close();
}

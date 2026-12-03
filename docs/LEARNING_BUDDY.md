# Learning buddy

A calm companion that sits beside the child during an activity. Two characters
share one controller, one AI service and one speech bubble.

| | |
|---|---|
| Rexy | Green dinosaur. Warm, steady encouragement. |
| Bleep | Helper robot. Clear, numbered, step-by-step guidance. |

## What it does

- **idle** – breathes and blinks slowly.
- **speaking** – the mouth moves while the voice plays.
- **celebrating** – arms up, soft glow and three slow stars.
- **guiding** – one arm raised and a pale attention ring.

The speech bubble has **replay**, **mute / text-only** and (by tapping the
character) a link to the buddy picker. It sits inside the screen layout, above
the activity, so it never covers a button or a question.

The choice and the mute setting are stored with `shared_preferences`
(`buddy_kind`, `buddy_muted`) and restored in `main()`.

## Files

```
lib/features/learning_buddy/
  models/buddy_kind.dart          enum, colours, names, moods
  services/buddy_ai_service.dart  abstract service + offline + HTTP
  controllers/buddy_controller.dart  state, persistence, voice, 4 hooks
  widgets/learning_buddy_widget.dart custom-painted characters
  widgets/buddy_panel.dart        character + speech bubble + controls
  screens/buddy_selection_screen.dart
```

Wired as a working reference in two number activities:
`lib/number_guess_screen.dart` (all four hooks) and
`lib/number_trace_screen.dart` (bubble, hint, celebration).

## The four hooks

```dart
final buddy = BuddyController.instance;

// 1. When the screen opens.
buddy.introduceLesson('How Many?', 'Count the fruit and choose the right number.');

// 2. When the child is right.
buddy.celebrateWin('You found four oranges.');

// 3. When the child taps "Need a hint?".
buddy.giveHint(_question, _wrongAttempts + 1);

// 4. When an answer is not right. The wording never blames the child.
buddy.explainStepByStep(_question, 'You chose two.');
```

Use `buddy.setMessage(text)` when the screen already has its own recorded line
and you only want the bubble to say something without a second voice.

## Adding it to another screen

1. Add `const BuddyPanel()` near the top of the screen's list.
2. Call one or more hooks from the places that already exist:

```dart
// e.g. numbers_learning_screen.dart
BuddyController.instance.setMessage('This is the number $n.');
...
BuddyController.instance.celebrateWin('You listened to the number $n.');
```

Nothing else is needed: the panel listens to the controller, the voice uses the
app's existing `BuddyVoice` (recorded clips first, device voice for new
sentences) and the choice is shared across screens.

## AI service

`BuddyAIService` has four methods, one per hook. The app uses
`RuleBasedBuddyAI`: offline, deterministic, literal, one or two short sentences,
no blame words. It is the default so every FYP demo works without a network.

`HttpBuddyAI` is a plain OpenAI-compatible chat completion with a strict system
prompt (literal language, no idioms, two sentences, no questions, no
exclamations, no criticism). It sanitises the reply (removes `!`, keeps two
sentences and 30 words) and silently falls back to the rule-based lines on any
error. To switch:

```dart
BuddyController.instance.ai = HttpBuddyAI(
  apiKey: const String.fromEnvironment('BUDDY_API_KEY'),
  baseUrl: const String.fromEnvironment('BUDDY_BASE_URL',
      defaultValue: 'https://api.openai.com/v1'),
  model: const String.fromEnvironment('BUDDY_MODEL',
      defaultValue: 'gpt-4o-mini'),
);
```

Then build with:

```bash
flutter build apk --release \
  --dart-define=BUDDY_API_KEY=sk-... \
  --dart-define=BUDDY_BASE_URL=https://api.deepseek.com/v1 \
  --dart-define=BUDDY_MODEL=deepseek-chat
```

Never commit a key. Without `BUDDY_API_KEY` the app stays on the offline
service, so an examiner can run it with no setup.

## Changing the buddy

- Tap the character in the buddy panel, or
- Home → Profile → Learning preferences → **Learning buddy → Change**.

Selecting Rexy or Bleep speaks a one-line greeting so the child hears the new
voice immediately.

## Tests

`test/learning_buddy_test.dart` covers:

- every rule-based line: two sentences, no blame words, numbered steps for
  Bleep;
- restoring the saved buddy and mute setting;
- the four hooks changing the message and pose;
- the panel rendering, the mute toggle and the pre-message fallback.

Widget tests pump frames instead of `pumpAndSettle`, because the buddy
animates forever by design.

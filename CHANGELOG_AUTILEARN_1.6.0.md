# Changelog — AutiLearn 1.6.0

Two requested changes: a more human voice with much simpler sentences, and
icon-only buttons for children who cannot read. No learning logic changed.

## Voice

- New voice: `en-US-EmmaMultilingualNeural`, rate -2% and pitch untouched. It is
  a conversational voice, not a narrator, and it no longer has the raised
  sing-song pitch that made the old clips sound synthetic.
- **Every line the app speaks is now a bundled recording.** The buddy, counting
  prompts, feedback, hints, number tracing and matching instructions all have
  clips, so the device's text-to-speech voice is no longer heard during
  learning. 211 clips, 2.58 MB (the old set was 372 long clips, 7.1 MB).
- Sentences are short and literal, the way a person speaks to a small child:
  - "You did it, nice!" / "You found four oranges." → **"Good job!"**
  - "Lovely practice. You traced the letter B." → **"Good job!"**
  - "That is okay. First count each fruit, then choose the last number." →
    **"First, count. Then choose."**
  - "Put five grapes in the basket. Tap a fruit or drag it in." →
    **"Put five grapes in the basket."** (the tap hint stays on screen)
  - "Oops, that is too many! We need three. Take two out." →
    **"Too many. Take one out."**
  - "Well done! You counted every fruit." → **"All done!"**
- Buddy lines: "Let's start. I will help you." / "Good job!" /
  "Look here. Count slowly." (Rexy) and "Let's start. One step at a time." /
  "Well done!" / "Step one. Count. Step two. Choose." (Bleep).
- The child's name is shown on the dashboard but is not spoken, because a name
  would need a recording. The praise is the short, human "Good job!".

## Buttons

Children in this age group cannot read, so actions are now visual:

- `AutiButton` shows only its icon when one exists (arrow, check, refresh,
  speaker, home). The label remains for screen readers and is shown only on
  parent-facing screens (`showLabel: true`): welcome, learning preferences,
  profile.
- The audio button is a speaker-only pill (or a small circle in toolbars).
- "Need a hint?" is a lightbulb icon.
- The tracing "Continue" dialog uses a check icon.
- Home lesson cards use a round play button instead of "Start Alphabet".
- The splash screen uses the play triangle alone instead of "PLAY".

## Verification

- `flutter analyze` — no issues.
- `flutter test` — 38 tests pass.
- Web build and Android release build succeed.
- Manual run: home, letters, Write Numbers and How Many? all show icon-only
  actions; a letter press and the buddy intro both request recorded clips
  (no device speech).

## Files

- `tool/generate_voice.py`, `assets/voice/`, `lib/voice_clips.dart`
- `lib/widgets/autilearn_components.dart` (icon-only button, speaker pill)
- `lib/main.dart` (card play button, parent-facing labels)
- `lib/numbers_screen.dart`, `lib/numbers_learning_screen.dart`,
  `lib/alphabet_trace_screen.dart`, `lib/number_trace_screen.dart`,
  `lib/number_guess_screen.dart`, `lib/matching_game_screen.dart`
- `lib/features/learning_buddy/**` (short fixed lines)
- `docs/VOICE.md`, `pubspec.yaml` (1.6.0+12)


---

# 1.7.0 — buddy everywhere, bigger counting fruit

## Buddy across the whole app

- The chosen buddy (Rexy or Bleep) now appears on: the home welcome banner, the
  welcome screen, every module hub, the alphabet list and letter lessons,
  letter tracing, numbers learning, Count Fruits, Write Numbers, How Many?,
  Matching and both discovery activities.
- Screens with their own greeting card use the buddy itself (no second
  character); screens without one get the full buddy panel with replay, mute
  and change.
- The letter lessons sync their speech bubble with the buddy, so the companion
  nods, celebrates and stays in step with what is spoken.
- The old bear mascot is gone; there is one companion everywhere.

## Bigger fruit, side by side with the number box (Write Numbers)

- The fruit and the tracing box are now side by side: a tall fruit panel on the
  left (150 px) and the writing box on the right.
- Fruit is much larger: 72 px for 1, 62 px for 2, 44 px for 3-4, 42 px for 5-6,
  32 px for 7-9 and 26 px for 10.
- Count Fruits tray fruit is 66 px (was 52) and the basket fruit is 42 px.

## Voice

- Removed the last device text-to-speech moments: end-of-activity lines in
  discovery ("Amazing work! You finished ...", "You have learned all ..."),
  matching "Almost! Try again.", counting "Play again", the finished counting
  card and bare shape/animal names now use recorded clips.
- 227 clips, 2.75 MB.

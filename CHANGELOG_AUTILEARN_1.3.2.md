# Changelog — AutiLearn 1.3.2

Two fixes requested after the 1.3.1 review. The visual design is unchanged.

## Fixed: "Trace & Write" stayed locked after finishing the alphabet

**Cause.** A lesson only recorded a letter when the child pressed **Next** or
**Back**. The first letter of each lesson (A, F, K, P, U) was displayed on open
but never recorded, and "Finish lesson" did not record the letter on screen.
A child who finished all five lessons reached **21 / 26**, and the hub unlocks
practice only at 26/26 — so step 02 stayed locked forever.

**Fix** (`lib/alphabet_screen.dart`):

- opening a lesson marks its first letter as explored;
- "Finish lesson" now marks every letter in that lesson, not only the current
  one, so finishing a lesson always adds its full 5 or 6 letters;
- the existing "Next"/"Back" behaviour is unchanged.

**Proof.** `test/alphabet_unlock_test.dart` opens Lesson 01, walks A → E, and
asserts that the repository holds all five letters. Manually, the hub now shows
`5 / 26` after one lesson instead of `4 / 26`.

## Changed: voice

The old voice was the device's default TTS at pitch **1.3**, which reads as
cartoonish and robotic.

- **141 neural recordings** (2.15 MB) are bundled in `assets/voice/` for every
  letter line ("Ay. Ah. Apple."), single letters, numbers 0–10, shapes,
  animals, lesson intros, tracing instructions and the main feedback lines.
  They are generated with the `en-US-AvaNeural` voice, so the learning content
  sounds like a person rather than a synthesiser.
- `lib/voice_clips.dart` maps the sentences the screens already speak to those
  files. Every module benefits without touching its UI code.
- The fallback device voice was improved too: pitch 1.0, default rate 0.48,
  completion callback for the mouth animation, and automatic selection of a
  natural English voice (`Ava`, `Aria`, `Samantha`, `Karen`, `Jenny`,
  `Google US English`) when installed.
- Only one clip can play at a time; starting a new sentence stops the previous
  one.
- **Preview Bobo's voice** in the settings sheet now plays a bundled clip.

Details and regeneration steps: `docs/VOICE.md`.

## Files

- `lib/alphabet_screen.dart` — unlock fix
- `lib/buddy.dart` — two-layer voice (clips + improved TTS)
- `lib/voice_clips.dart` — generated map (new)
- `assets/voice/` — 141 MP3s (new)
- `tool/generate_voice.py` — reproducible generator (new)
- `docs/VOICE.md` — documentation (new)
- `test/alphabet_unlock_test.dart` — regression test (new)
- `pubspec.yaml` — `audioplayers`, voice assets, version 1.3.2+8

## How to test

1. Alphabet → Lesson 01 → press **Next** through E → **Finish lesson**. The hub
   should show `5 / 26`. Repeat lessons 02–05: `26 / 26` and step 02
   ("Trace & Write") becomes tappable.
2. Alphabet → any letter: the voice should sound like a person ("Ay. Ah.
   Apple."), not the old robotic TTS.
3. Numbers, Shapes and Animals: open a lesson; the item lines use the same
   recorded voice. Dynamic sentences (counting feedback) use the improved
   device voice.
4. Settings → **Preview Bobo's voice** plays the recorded greeting.

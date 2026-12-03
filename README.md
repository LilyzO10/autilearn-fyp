# AutiLearn

A calm, predictable learning app for autistic kindergarten children. Four
modules — Alphabet, Numbers, Shapes & Colours, and Animals — each follow the
same path: **learn first, then practise**, with no timers, no losing points and
no public ranking.

Design direction: Korean-minimal, low-stimulation. See
`UI_DIRECTION_KOREAN_MINIMAL.md` and `AUTILEARN_DESIGN_TOKENS.md`.

## Running it

```bash
flutter pub get
flutter run                  # pick a device
flutter test                 # 24 unit + widget tests
flutter analyze              # 0 issues
flutter build apk --release  # or: flutter build web --release
```

Flutter 3.41.x / Dart 3.11.5 are what this is verified against.

## How learning works

| Module | Learn | Practise | Unlock rule |
|---|---|---|---|
| Alphabet | Meet A–Z, hear each letter | Trace & write | all 26 letters seen |
| Numbers | Meet 0–10 | Count fruit into a basket | all 11 numbers seen |
| Shapes & Colours | Six shapes with colours | Find & match | all 6 seen |
| Animals | Seven animals with one fact each | Animal challenge | all 7 seen |

**Stars are a ceiling, never a score.** A child who earns three stars keeps
three stars forever; replaying badly cannot take them away. That rule lives in
one place (`ProgressRepository.awardStars`) and is covered by regression tests,
because it used to be broken: the alphabet screen recomputed stars from the
current letter group and silently downgraded progress.

## Project layout

```
lib/
  main.dart                        app shell, landing, profile, dashboard
  data/
    progress_store.dart            ProgressStore interface + prefs / memory impls
    progress_repository.dart       the only place progress rules live
  module_hub_screen.dart           learn → practise path per module
  alphabet_screen.dart             alphabet reading lessons
  alphabet_trace_screen.dart       finger tracing (records attempts, not accuracy)
  numbers_learning_screen.dart     numbers 0–10 recognition
  numbers_screen.dart              counting-fruit game
  discovery_module_screen.dart     shapes & animals, learn + match
  buddy.dart                       Bobo the character + text-to-speech
  app_colors.dart                  design tokens
  widgets/autilearn_components.dart  shared UI kit (buttons, cards, bars)
test/
  progress_repository_test.dart    rules: stars, unlocks, profile, settings
  app_smoke_test.dart              dashboard renders, navigation, gate states
```

`SharedPreferences` is touched in exactly one place (`main.dart`). Everything
else depends on `ProgressRepository`, so progress logic is testable without a
device and storage can be swapped without touching a screen.

## Known limitations

- Alphabet tracing records that an attempt happened. It does not grade
  letter-shape accuracy — that needs a recognition model or path comparison.
- Speech is English (`en-US`). Letters, numbers, shapes, animals and the main
  instructions are bundled neural recordings (see `docs/VOICE.md`); longer
  dynamic sentences fall back to the device voice. UI strings are hardcoded
  English.
- Bobo's idle animation repeats continuously; there is no reduced-motion
  handling yet.

## Version history

See `CHANGELOG_AUTILEARN_1.1.md`, `1.2`, `1.3`, `1.3.1`, `1.3.2`, `1.4.0`, `1.5.0` and `1.6.0`.

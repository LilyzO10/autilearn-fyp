# AutiLearn v1.3.1 — Progress correctness and a testable foundation

This release is a refactor under the hood; the UI is intentionally unchanged.

## Fixed

- **Stars could go down.** The alphabet group screen recomputed stars from the
  current group (6–7 letters) and wrote them unconditionally, so revisiting an
  early group could turn 3 stars into 1. Stars are now awarded through one
  function that only ever raises them.
- **Star source was inconsistent.** Alphabet stars came from a different rule
  (letters traced) than the learn screen's coverage rule, and both wrote the
  same key. Coverage and tracing now both feed the same repository, which
  keeps the highest value.
- **Muted Bobo still animated.** `BuddyVoice.say` set the talking state before
  checking the voice setting, so his mouth moved silently with voice off.
- **Profile switching no longer risks progress.** Clearing the profile removes
  only the profile keys; earned stars and seen items are kept.

## Changed

- Introduced `lib/data/` with `ProgressStore` (interface), `PrefsProgressStore`
  (production) and `MemoryProgressStore` (tests/previews).
- `ProgressRepository` is now the single owner of every progress rule: stars,
  seen items, unlock thresholds, tracing, profile and voice settings. Module
  keys and lesson counts live in one enum instead of string literals scattered
  across six files.
- `SharedPreferences` is constructed in `main.dart` only and passed nowhere
  else; screens take a `ProgressRepository`.
- Removed dead code: `ModuleCard`, the unreachable `ModuleScreen` placeholder
  and the unused `BuddyBanner`. Module routing is exhaustive over
  `ModuleHubKind`, so a new module cannot silently fall through to a stub.
- `dart:math`, unused imports and the deprecated `Switch.activeColor` cleaned
  up; `flutter analyze` is now clean.

## Added

- 24 tests: 18 unit tests over the progress rules (including a regression test
  that would have caught the star downgrade) and 6 widget tests covering
  dashboard rendering, navigation into each hub, and the locked/unlocked
  practice gate.
- A real README describing the learning model and project layout.

## Notes for the next version

- Localisation (English + Korean) and a bundled Hangul font.
- Reduced motion: respect `MediaQuery.disableAnimations` for Bobo's loop.
- Text scaling: the dashboard cards use fixed heights and will overflow at
  large text sizes.

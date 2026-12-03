# Changelog — AutiLearn 1.4.0

Design is unchanged. This release fixes the remaining voice problems and adds
the three number activities that were requested.

## Voice

- **Every letter now speaks exactly what is on screen**: "Ay. Ay is for apple."
  The old line inserted a phonics sound ("Ay. Ah. Apple."), which the device
  voice turned into things like "Q, Quo Queen". The recorded line is now
  "Cue. Cue is for queen." for Q.
- **The last letter of each lesson no longer falls back to the device voice.**
  The praise sentence ("Great learning! You explored 5 letters.") used to be
  appended to the spoken line, so E, J, O and T never matched a recording and
  Z lost its line to the completion message. Praise now stays in the speech
  bubble and the letter line always plays its clip. Verified: opening Lesson 01
  and pressing Next to E requests the E recording, and Q requests the Q
  recording.
- **Counting prompts are recorded**: "Put five grapes in the basket. Tap a
  fruit or drag it in.", "Yes! five grapes. Great job!" and "The basket is
  empty. Add five grapes!" now exist for every fruit and every number 1-10.
  Mistake feedback uses two gentle recorded lines ("Almost! Try again.",
  "Oops, too many! Take some out.") instead of reading a generated sentence.
- **New activity lines** are recorded too: number tracing, "How many apples?",
  matching instructions, "Great counting!", "Well done! You counted every
  fruit.", "Amazing! You matched every pair.".
- 364 clips, 7.1 MB. See `docs/VOICE.md`.

## New: Write Numbers (Numbers, step 03)

- Trace digits 0-10 over a pale guide, the same gesture as letter tracing.
- Each card shows **the same number of fruit** as the digit (for example three
  bananas on the 3 card) and says the number.
- "Check my practice" records the attempt and shows a short confirmation;
  progress is "N / 11 practised", with a Number Writer badge on the hub.
- Implementation: `lib/number_trace_screen.dart`,
  `ProgressRepository.tracedNumbers()/markTracedNumber()`.

## New: How Many? (Numbers, step 04)

- Five rounds. A group of 1-6 fruit is shown with only **three** number
  choices.
- A wrong tap is not punished: the choice fades, Bobo says "Almost! Try again."
  and the child can try again. A correct answer turns green and offers the next
  round.
- Stars at the end are a ceiling (3/2/1), never a score that can go down.

## New: Matching Game (home)

- Three pairs per round, two rounds. Numbers on the left, fruit groups on the
  right, both shuffled.
- The child **draws a line with a finger** from a number to the fruit group —
  the same stroke gesture as tracing. Correct pairs lock in a green line;
  a wrong connection simply disappears with a gentle "Almost! Try again."
- Tapping a number and then a fruit group also works, for children who find
  dragging difficult.
- Implementation: `lib/matching_game_screen.dart`, with a custom painter for
  the lines and dots.

## Navigation

- Home: a fifth card, **Matching Game**, after Animals.
- Numbers hub: steps 03 Write Numbers and 04 How Many?, available alongside
  Learn and Count. Count still unlocks after all 11 numbers are seen.

## Verification

- `flutter analyze` — no issues.
- `flutter test` — 28 tests pass, including new tests for the three activities.
- Web build and Android release build succeed.
- Manual run: matched all three pairs in both rounds with drawn lines; traced a
  number and confirmed the dialog; answered a counting question; confirmed the
  E and Q recordings are requested instead of the device voice.

## Files

- New: `lib/number_trace_screen.dart`, `lib/number_guess_screen.dart`,
  `lib/matching_game_screen.dart`, `test/number_games_test.dart`
- Changed: `lib/alphabet_screen.dart`, `lib/numbers_screen.dart`,
  `lib/module_hub_screen.dart`, `lib/main.dart`,
  `lib/data/progress_repository.dart`, `lib/widgets/autilearn_components.dart`
  (button labels shrink instead of overflowing), `tool/generate_voice.py`,
  `lib/voice_clips.dart`, `assets/voice/`, `docs/VOICE.md`, `pubspec.yaml`

# Changelog — AutiLearn 1.5.0

Adds the Learning Buddy and keeps every number activity inside the Numbers
module. The visual design of the existing screens is unchanged.

## New: Learning Buddy (Rexy and Bleep)

A calm companion that sits above the activity, inside the normal layout, so it
never covers a question or a button.

- **Rexy** the dinosaur: steady, warm encouragement.
- **Bleep** the robot: numbered, step-by-step guidance.
- Four states, all painted in Flutter (no image assets): idle breathing and
  blinking, speaking mouth, celebrating with a soft glow and slow stars, and a
  guiding pose with a raised arm and pale attention ring.
- Speech bubble with **replay**, **mute / text-only**, and a tap-to-change link.
- The choice and mute setting persist (`buddy_kind`, `buddy_muted`).
- Pick a buddy from the panel or from Learning preferences → Learning buddy.

### Hooks

`BuddyController` exposes the four requested events:

```dart
introduceLesson(title, goal);
celebrateWin(contextMessage);
giveHint(questionContext, attemptCount);
explainStepByStep(questionContext, wrongAnswer);
```

`setMessage()` updates the bubble without speaking, for screens that already
play their own recorded line.

### AI

`BuddyAIService` has an offline `RuleBasedBuddyAI` (default, deterministic,
literal, one or two sentences, no blame words) and a configurable
`HttpBuddyAI` (OpenAI-compatible, strict system prompt, sanitised replies,
automatic fallback). Configure with `--dart-define=BUDDY_API_KEY=...`,
`BUDDY_BASE_URL`, `BUDDY_MODEL`. See `docs/LEARNING_BUDDY.md`.

### Where it is wired

- **How Many?** — all four hooks: intro on open, celebration on a correct
  answer, a "Need a hint?" button, and a step-by-step explanation on a wrong
  tap (no red, no blame).
- **Write Numbers** — bubble, hint when the stroke is too short, celebration
  after "Check my practice".

The buddy is a drop-in panel plus hook calls; `docs/LEARNING_BUDDY.md` shows the
three lines needed for another screen.

## Changed: all number activities now live in Numbers

- The standalone **Matching Game** card that sat below Animals on Home is
  removed.
- Matching is now **Numbers → 05 Matching Game**, alongside 03 Write Numbers
  and 04 How Many?. Nothing new appears below Animals.

## 1.5.1: livelier buddy

The first painted version read as stiff, so both characters were redrawn and
re-animated:

- Rexy has a rounder head, a short snout, visible arms, feet and a thicker
  wagging tail, with a soft outline and gradient shading.
- Rexy blinks (including a double blink), looks slowly left and right, tilts
  his head, wags his tail and waves every few seconds; he gives a small
  greeting bounce when he starts speaking.
- Bleep hovers on flickering jets, sways its antenna, has a moving scan line on
  its screen, eyes that blink and look around, and chest lights that chase in
  sequence.
- Celebrating: a soft hop, both arms waving, happy closed eyes and small stars
  that keep drifting up and fading while the mood lasts.
- Guiding: one arm points with a warm dot, the ring breathes and the head
  tilts towards the activity.

All motion is eased and slow: no flashing, no shaking, no sudden jumps.

## Verification

- `flutter analyze` — no issues.
- `flutter test` — 38 tests pass (10 new for the buddy).
- Manual run: Rexy and Bleep switch and persist; a wrong answer gives the
  guiding pose and a calm explanation; a correct answer gives the celebrating
  pose, stars and "Step complete."; the mute toggle shows "Text only" and
  disables replay; the hint button works; the picker is reachable from the
  panel.

## Files

- New: `lib/features/learning_buddy/**` (models, services, controllers,
  widgets, screens), `test/learning_buddy_test.dart`, `docs/LEARNING_BUDDY.md`
- Changed: `lib/main.dart` (settings entry, load at start),
  `lib/number_guess_screen.dart`, `lib/number_trace_screen.dart`,
  `lib/module_hub_screen.dart` (step 05, matching import), `pubspec.yaml`
  (`http`, version 1.5.0+10)

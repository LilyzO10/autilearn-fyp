# AutiLearn 1.9.0 — Rive buddies

Rexy and Bleep are now vector-animated in Rive instead of being painted by
`CustomPainter`. The painted version stays as a fallback.

## What changed

* Added `rive: 0.13.20` (legacy runtime, supports plain animations without a
  state machine).
* New source project in `rive/` (RML): two artboards, `Rexy` and `Bleep`.
* New asset `assets/rive/buddies.riv` (22 KB) with three animations per buddy:
  * `idle` — breathing/hovering, blinking, tail sway or antenna glow;
  * `speak` — mouth movement and a small head bob while the voice talks;
  * `cheer` — one hop, arms up, three sparkles, then settles.
* `LearningBuddyView` now loads the Rive artboard that matches the selected
  buddy and switches animation on mood/talking changes.
* `RiveBuddyConfig.enabled` plus `test/flutter_test_config.dart` turn Rive off
  in widget tests (the runtime's native text helper is not available in the
  headless test host), so the old painter is exercised there.

## Art

Both characters were drawn by hand as RML vector shapes (ellipses, rounded
rectangles, polygons, gradients, feathers). No Quiver credits were used: the
`rive illustrate` command needs agent credits and the account used has none.

The script is hand-authored — Rexy's eyes, snout, nostrils, smile, spikes, arms,
feet and tail; Bleep's visor, antenna, ear pods, chest light, arms and hover
jets — with soft gradients and shadows, then keyframed.

## Verified

* `rive . --verify` — 0 errors, 0 warnings.
* `flutter analyze` — 0 issues.
* `flutter test` — 73/73.
* Chrome 430×930: Rexy in the Learn banner and buddy panel, Bleep after
  selecting it in Choose your buddy, both served from the single `.riv`.

## Known limits

* The free Rive plan watermarks *published pages/apps*, not this embedded
  artboard. Re-publishing from `rive/` needs a signed-in CLI.
* Rive is disabled in widget tests (native helper missing); the fallback painter
  is tested instead.
* `guiding` maps to the `idle` animation for now; a dedicated wave/point
  animation can be added to the same artboards later.

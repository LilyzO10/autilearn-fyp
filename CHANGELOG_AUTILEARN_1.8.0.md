# AutiLearn 1.8.0

Supervisor feedback round: clearer pages, saved progress, and gentle difficulty
levels with visual clues.

## 1. Home, Learn and Profile are now three different places

* **Home** is a calm welcome page: the word *AutiLearn* animates in letter by
  letter, floats slowly, and a single play button opens learning. The duplicate
  dashboard that used to sit on Home is gone.
* **Learn** holds the lesson list, stars summary and module cards.
* **Profile** shows the child's name, avatar, stars and per-module progress:
  letters/numbers/shapes introduced, letters/numbers/shapes traced, animals met.

Nothing about the existing lesson screens, colours or buddy was redesigned.

## 2. Where progress is stored (no database)

Progress is saved **on the device** with `shared_preferences`, under one child
profile per device. That is enough for a kindergarten app, keeps children's data
off any server, and works offline. No child ID or password is created because
the children cannot read or type, and a login screen would add a step between the
child and the lesson.

If the project later needs several children on one device, or progress across
devices, the next step is a small backend (for example Supabase) with parent
accounts. The repository is already isolated behind `ProgressStore`, so that
change does not touch the lesson code.

`Start a new child` now asks for confirmation and clears the previous child's
progress, so two children never share the same stars by accident.

## 3. Two quiet difficulty levels (never shown in the UI)

Each tracing activity (letters, numbers) and Count Fruits has two levels:

| Level | Letters / numbers | Count Fruits |
| --- | --- | --- |
| 1 | animated stroke-order clue with arrows | animated finger dragging a fruit to the basket |
| 2 | no clue, only the pale guide | no clue |

The level is stored per activity and changes silently using three rules:

* after at least 5 attempts, **80% or more** correct → move up one level;
* **below 50%** correct → move down one level and bring the clue back;
* otherwise stay.

Only one change is allowed per five new attempts, so five lucky answers cannot
skip a level. The thresholds live in `AdaptiveConfig` and can be tuned without
touching the screens.

## 4. Stroke-order clues

`lib/features/tracing/stroke_hints.dart` contains hand-authored stroke paths for
A–Z, 0–9 and 10. Each stroke shows:

* a white arrow with a coloured outline at its **start**, pointing the way;
* a coral line that grows along the stroke;
* a moving tip dot;
* earlier strokes left very faint, later strokes hidden.

The clue pauses the moment the child touches the canvas, and comes back when the
canvas is cleared. Counting fruit shows a small strip between the tray and the
basket: fruit → dotted path → basket, with a finger travelling along it.

## 5. Tests

`flutter analyze` — 0 issues.

`flutter test` — **73 tests**, including:

* the three adaptive rules, the five-attempt guard, the top/bottom limits;
* a stored level rising and falling;
* every letter and digit having a valid clue;
* the clue visible at level 1 and hidden at level 2 (letters and counting);
* the numbers lesson advancing and recording progress;
* starting a new child clearing all records.

## 6. Known limits

* The stroke paths are a teaching skeleton, not the exact font outline; the
  arrows can sit a few pixels away from the pale glyph on unusual screen sizes.
* Levels are applied to letter tracing, number writing and Count Fruits. The
  How Many? and Matching games still have a single level.
* Thresholds were tuned on synthetic strokes, not yet on real children's
  drawings; teachers should review them during the pilot.

# AutiLearn Home Dashboard Update

## Implemented in this milestone
- Updated the application theme to a restrained lavender and warm-neutral palette.
- Reworked the home dashboard with a child greeting and profile shortcut.
- Added a calm welcome banner with the existing Bobo character. Tapping Bobo plays a short spoken greeting through the existing text-to-speech service.
- Added a learning-star summary using the existing Alphabet and Numbers star values. No unrecorded daily-goal or completion statistics are displayed.
- Standardised the four learning module previews as wide horizontal cards with supplied module illustrations, short descriptions and descriptive actions.
- Added a Play and Practise card.
- Added bottom navigation for Home, Learn and Profile. Learn scrolls to the lesson list; Profile opens a child profile sheet and supports changing the child profile.
- Kept the existing Alphabet and Numbers screens and their navigation intact.
- Used a centred maximum content width for improved tablet layouts.

## Not included in this milestone
- New Shapes & Colours or Animals learning activities; their existing destination remains a placeholder.
- A real daily streak, daily goal, lesson-completion percentage or analytics dashboard. These should only be added after the application records the required data.
- A parent authentication system or protected settings area.

## Run and verify
From the `autilearn` project folder:

```bash
flutter pub get
flutter analyze
flutter run
```

Check the dashboard on a narrow Android phone and a tablet. In particular, verify the module card text, Bobo banner, bottom navigation, profile sheet, and navigation to Alphabet and Numbers.

The current editing environment does not include the Flutter SDK, so a local Flutter build and device-level visual test are still required.

## AutiLearn softened blue-and-sunshine palette

The app now uses a central colour token file at `lib/app_colors.dart`. The original brand colours (#597CFF, #FFDA2C and #ACBEFF) have been softened and extended with accessible neutrals. See `AUTILEARN_DESIGN_TOKENS.md` for the full palette and usage rules.

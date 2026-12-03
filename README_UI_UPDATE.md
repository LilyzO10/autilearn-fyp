# AutiLearn UI Update

## Design direction
Korean-inspired minimal interface adapted for autistic kindergarten learners:
- Soft lavender as the main interface colour.
- White surfaces and restrained pastel accents for learning categories.
- Plain language and descriptive actions.
- Consistent rounded cards, spacing and typography.
- Minimal decoration and gentle animation.
- Large touch targets and predictable navigation.

## Home dashboard milestone
- Child greeting and profile shortcut.
- Bobo welcome banner with optional tap-to-speak greeting.
- Learning-star summary based only on existing stored Alphabet and Numbers star values.
- Four wide horizontal module preview cards using the supplied learning illustrations.
- Play and Practise entry card.
- Bottom navigation: Home, Learn and Profile.
- Profile sheet with child name, avatar, star total and change-profile action.
- Responsive maximum content width for tablet layouts.

## Existing features preserved
- Child profile values stored in SharedPreferences.
- Alphabet learning screen and its navigation.
- Numbers learning screen and its navigation.
- Existing Bobo character and text-to-speech service.
- Existing supplied learning assets.

## Current limitations
- Shapes & Colours and Animals still open the existing placeholder screen.
- Games still open the existing character animation test screen.
- The star summary only adds the stored Alphabet and Numbers star values; it is not a full learning analytics system.
- No daily streak, daily goal, or lesson completion rate is displayed because those values are not currently recorded.

## Run and verify
From the `autilearn` project folder:

```bash
flutter pub get
flutter analyze
flutter run
```

Test on a narrow phone and a tablet. Check card text fit, image scaling, Bobo banner, bottom navigation, profile sheet, and Alphabet/Numbers navigation.

The editing environment used for this update does not have the Flutter SDK, so a Flutter build and device-level visual test must still be completed locally.

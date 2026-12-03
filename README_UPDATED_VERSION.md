# AutiLearn — Updated VS Code Project

This update continues the existing Flutter/Dart application. It does not replace the project with a new app.

## Included updates

- Preserved the existing onboarding, child profile storage, Alphabet module, Numbers counting activity, Bobo mascot and existing games entry point.
- Added functional Shapes & Colours and Animals modules with introduction, visual learning cards, replayable text-to-speech, selection activities, gentle feedback, progress indicators and saved stars.
- Integrated the supplied `element 2.zip` image collection into `assets/module_elements/`.
- Updated the dashboard routes so Shapes & Colours and Animals open their learning modules instead of a placeholder.
- Added Games to the bottom navigation, resulting in Home, Learn, Games and Profile.
- Included the approved UI reference boards in `docs/design_references/` for visual comparison.
- Retained the Soft Blue & Sunshine design tokens and the horizontal landscape module cards.

## Design system

- Primary blue: `#6F8BEB`
- Accessible action blue: `#4969CC`
- Soft yellow: `#F5D96A`
- Light blue: `#B8C7F5`
- Background: `#F5F7FF`
- Main text: `#29344D`
- Secondary text: `#667085`
- Surface: `#FFFFFF`
- Border: `#E4E9F5`

The interface follows the agreed direction: Korean-inspired minimalist, autism-informed and child-friendly. It uses short instructions, one main task at a time, optional replayable audio, large touch areas, calm colours and positive non-punitive feedback.

## Open in VS Code

1. Extract this ZIP.
2. Open the extracted `autilearn` folder in VS Code (the folder containing `pubspec.yaml`).
3. In the VS Code terminal, run:

   ```bash
   flutter pub get
   flutter analyze
   flutter run
   ```

## Notes

- The source environment used to prepare this ZIP did not have the Flutter or Dart SDK installed. The archive and asset paths were checked, but a Flutter build/device run could not be executed here. Run the commands above in your Flutter-enabled VS Code environment and share any analyzer output if you want the remaining environment-specific issues fixed.
- Existing Alphabet and Numbers functionality has been retained rather than replaced.


## Version 1.2.0 — Figma component integration

The latest Figma component export is preserved under `design_reference/`.
Its button, audio, selection, progress, feedback, toggle and slider patterns have been translated into reusable Flutter controls in `lib/widgets/autilearn_components.dart`.

The shared controls are used across the Home dashboard, Alphabet, Numbers, Shapes & Colours, Animals and Learning Preferences. Spoken instructions can be switched off, and Bobo's voice speed can be adjusted and saved.

See `docs/FIGMA_COMPONENT_IMPLEMENTATION.md` for the element-to-widget mapping.


## Version 1.2.1 — Visual cleanup and opening animation

The animal, shape, fruit and basket PNGs now use transparent backgrounds. The supplied AutiLearn title animation is used on a new opening screen. The PLAY button opens the saved child's dashboard or first-time child profile setup.


## Version 1.3.0 — Learning paths and autism-informed gamification

All four modules now have separate Learn and Practice stages. Numbers introduces 0–10 before unlocking fruit counting. Alphabet adds guided finger tracing after all letters have been visited. Shapes & Colours and Animals use the latest supplied transparent artwork. The opening title animation is shown on a light background. The Teng Teng/Kenney prototype has been removed. See `docs/OCTALYSIS_AUTISM_INFORMED_GAMIFICATION.md` for how the eight Core Drives are adapted without high-pressure mechanics.

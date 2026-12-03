# AutiLearn v1.2.0 — Figma Component Integration

## What's changed
- Reviewed the latest `AutiLearnButton (1).svg` Figma component board.
- Added a reusable Flutter component library for button variants, audio controls, icon buttons, choice cards, progress indicators, feedback panels, preference toggles, sliders and bottom navigation.
- Applied the shared components to the dashboard, onboarding, profile/preferences, Alphabet, Numbers, Shapes & Colours and Animals.
- Added saved spoken-instruction preference and adjustable Bobo speech rate.
- Updated discovery activity cards and feedback to use consistent selected, correct and retry states.
- Kept the existing Soft Blue & Sunshine palette, Bobo mascot, module content and local progress storage.
- Preserved the supplied Figma SVG in `design_reference/` and documented its mapping to Flutter widgets.

## Validation
- ZIP archive integrity checked after packaging.
- Dart source delimiter balance and asset references checked.
- A Flutter SDK is not available in the packaging environment, so `flutter analyze` and a device build must be run locally in VS Code.
- Integrated the supplied mixed-fruit and basket PNG assets into the Numbers counting activity; fruit pieces remain individually tappable/draggable, and the supplied basket artwork labels the drop target.


## v1.2.1 — Visual cleanup and animated opening
- Removed white backgrounds from animal, Shapes & Colours, and basket/fruit illustrations; the cut-outs now sit directly on the pastel card surfaces.
- Added the supplied AutiLearn title animation as a lightweight looping GIF.
- Added a new opening screen with a PLAY button before the child profile and module dashboard.
- Preserved the original MP4 animation in `design_reference/`.

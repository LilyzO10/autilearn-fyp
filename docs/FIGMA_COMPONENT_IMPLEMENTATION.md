# AutiLearn Figma Component Implementation (v1.2.0)

The supplied `AutiLearnButton_Figma_Components.svg` is preserved in `design_reference/` as the source-of-truth visual reference. It is a complete vector component board, not a single icon or a screen background, so it is not loaded as one giant image in the running app. Its visual language and control patterns have been translated into reusable Flutter widgets.

## Figma-to-Flutter mapping

| Figma element / state | Flutter implementation | Where used |
|---|---|---|
| Primary filled action button | `AutiButton(style: primary)` | Onboarding, dashboard, learning activities |
| Secondary / white button | `AutiButton(style: secondary)` | Back, Home, retry and secondary actions |
| Outlined button | `AutiButton(style: outline)` | Profile close action |
| Soft pastel button | `AutiButton(style: soft)` | Available for secondary learning actions |
| Sunshine / highlight button | `AutiButton(style: yellow)` | Available for reward and emphasis actions |
| Icon button | `AutiIconButton` | Child profile |
| Audio / replay control | `AutiAudioButton` | Alphabet, Numbers, Shapes & Colours, Animals and preferences |
| Selected answer / option card | `AutiChoiceCard` | Shapes & Colours and Animals activities |
| Progress bar with count | `AutiProgressBar` | Numbers, Shapes & Colours and Animals |
| Lesson step indicators | `AutiStepDots` | Shapes & Colours and Animals |
| Positive / retry feedback panel | `AutiFeedbackCard` | Discovery activities |
| Preference toggle | `AutiSettingTile` | Learning preferences |
| Preference slider | `AutiSliderTile` | Bobo voice speed |
| Bottom navigation | `AutiBottomNavigationBar` | Main dashboard |

## Accessibility and autism-informed behaviour

- Buttons and interactive tiles expose semantic labels and selected / enabled states.
- Main action controls are at least 48 logical pixels high.
- Instructions remain short and replayable.
- Answer choices have a clear selected state and a separate positive completion state.
- Incorrect answers are handled with calm, non-punitive language.
- Spoken instructions can be switched off.
- Bobo's speech rate can be adjusted and saved locally.
- The design uses stable layouts, controlled pastel surfaces and clear contrast. Colour is not the only signal for a selected answer.

## Main implementation files

- `lib/widgets/autilearn_components.dart` — shared component library.
- `lib/main.dart` — dashboard, onboarding, profile, preferences and navigation.
- `lib/alphabet_screen.dart` — alphabet learning controls.
- `lib/numbers_screen.dart` — fruit counting controls.
- `lib/discovery_module_screen.dart` — Shapes & Colours and Animals learning activities.
- `lib/buddy.dart` — Bobo voice and speech-rate setting.

The original module logic and local SharedPreferences progress keys are retained. The new widgets replace repeated one-off control styling so future screens can use the same component system.


## v1.2.1 visual cleanup and animated launch

- Replaced white-background illustrations with transparent PNG cut-outs for the animal and Shapes & Colours module cards and learning activities.
- Removed white backgrounds from the basket and mixed-fruit artwork used in the Numbers activity, including the white interior of the basket.
- Added the supplied AutiLearn title animation as an optimized looping GIF at `assets/ui/autilearn_title.gif`.
- Added `AutiLearnLandingScreen` as the first screen on every app launch. The animation plays automatically and the yellow PLAY button is always available.
- PLAY opens the saved child's module dashboard when a child profile already exists. For a first-time user it opens the existing child profile setup, then continues to the dashboard.
- The original MP4 is preserved in `design_reference/AutiLearn_title_original.mp4`.

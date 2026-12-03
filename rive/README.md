# Rive buddies — Rexy and Bleep

This folder is the **source** of `assets/rive/buddies.riv`, the two animated
companions used by the app. It is a Rive CLI (RML) project; the `.riv` is built
from `scene.rml`, not drawn in the Rive editor.

## What is inside

| Artboard | Animations | Used for |
| --- | --- | --- |
| `Rexy` | `idle`, `speak`, `cheer` | the dinosaur buddy |
| `Bleep` | `idle`, `speak`, `cheer` | the robot buddy |

* `idle` — breathing/hovering, blinking, tail sway (Rexy) or antenna glow (Bleep).
* `speak` — mouth movement and a small head bob while the voice talks.
* `cheer` — one hop, arms up and three sparkles; plays once.

The Flutter side (`lib/features/learning_buddy/widgets/learning_buddy_widget.dart`)
maps `BuddyMood.celebrating` → `cheer`, `talking` → `speak`, everything else →
`idle`, and falls back to the old CustomPainter buddy if the asset cannot load.

## Working on it

```bash
cd rive
rive .                 # live preview window, rebuilds on save
rive . --verify        # compile only, no file written
rive . --screenshot --advance=1
```

`rive` is installed at `%USERPROFILE%\.rive\bin\rive.exe` (v1.12.0).

## Rebuilding the asset

```bash
cd rive
rive . --publish=local          # needs: rive login
cp build/rive-buddies.riv ../assets/rive/buddies.riv
```

`--publish` signs the file; the current file contains no scripts, so the CLI
reports "no scripts to sign, writing unsigned riv". A free Rive plan adds a
Rive splash only to published web/apps, not to this embedded artboard.

Scripts are not used, so all animation is keyframe-based and runs offline.

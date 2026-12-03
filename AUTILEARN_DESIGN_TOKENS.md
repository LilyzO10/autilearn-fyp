# AutiLearn Design Tokens

Design direction: Korean-inspired minimalism with a softened blue-and-sunshine brand palette. The palette retains the identity of the user's original colours (#597CFF, #FFDA2C, #ACBEFF), but reduces saturation for a calmer interface.

## Brand colours

| Token | Hex | Use |
|---|---|---|
| `primary` | `#6F8BEB` | Brand blue, selected states, decorative accents |
| `primaryDark` | `#4969CC` | Primary actions and readable blue text |
| `sunshine` | `#F5D96A` | Small highlights, rewards, secondary emphasis |
| `softBlue` | `#B8C7F5` | Soft panels and selected navigation backgrounds |

## Neutrals

| Token | Hex | Use |
|---|---|---|
| `background` | `#F5F7FF` | App page background |
| `surface` | `#FFFFFF` | Cards, sheets and navigation |
| `text` | `#29344D` | Main text |
| `mutedText` | `#667085` | Supporting text |
| `border` | `#E4E9F5` | Dividers and subtle outlines |

## Module surfaces

- Alphabet: `#F9E9EC` with `#9C6272` accent.
- Numbers: `#EAF0FC` with `#526FB8` accent.
- Shapes & Colours: `#FFF5D9` with `#92762D` accent.
- Animals: `#EAF1E8` with `#617B5C` accent.

## Usage rules

1. Use `background` for the overall screen and `surface` for cards.
2. Use `primaryDark` for important buttons with white text. Do not put small white text on the lighter `primary` colour.
3. Use `sunshine` as an accent, not as a large page background or small text colour.
4. Keep module surfaces low-saturation and use one accent colour per module.
5. Avoid strong gradients. If used, keep them subtle and limited to a welcome banner.
6. Maintain large touch targets, clear labels, predictable layouts and optional audio/animation.
7. Do not communicate success or errors using colour alone; include clear text and familiar icons.

## Component guidance

- Button height: 48–52 logical pixels minimum.
- Card radius: 18–24 logical pixels.
- Consistent page padding: 16–24 logical pixels.
- Main heading: 22–28 sp; section heading: 18–22 sp; body: 14–16 sp.
- Keep one clear primary action per screen where practical.

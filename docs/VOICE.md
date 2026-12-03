# Voice system

AutiLearn uses two layers of speech so the learning content sounds like a
person, while the app can still say any dynamic sentence.

## 1. Bundled neural recordings (`assets/voice/`)

The learning content is pre-rendered with Microsoft's neural voice
`en-US-EmmaMultilingualNeural` (cheerful, clear, conversational) and shipped with the app as
211 short MP3s (2.6 MB total):

- every alphabet line: "Ay. Ay is for apple." - the exact sentence on screen
- every letter on its own ("Ay.") for the tracing screen
- numbers 0–10 ("Zero.") and the number word alone
- the six shapes and seven animals, with their one-line description
- the five lesson intros, the tracing instruction, the two quiz prompts,
  "Well done!", "Try again", "Listen" and the completion lines
- every counting prompt and success line for six fruits and numbers 1-10
  ("Put five grapes in the basket. Tap a fruit or drag it in.")
- number tracing ("Trace the number three."), the counting game
  ("How many apples?", "Great counting!") and the matching game lines

`lib/voice_clips.dart` maps the exact sentence the app already speaks to its
file, so no screen had to change how it calls `BuddyVoice.say(text)`.

No audio from textbooks, YouTube or other apps is used. The voice is
synthesised, not sampled.

## 2. Device voice fallback

Almost every sentence is in the table, so the platform voice is only a last
resort for text added later. The fallback was also improved:

- pitch `1.0` instead of `1.3` (the raised pitch was the "cartoon" problem)
- rate from the child's setting, default 0.48
- waits for the completion callback before lowering Bobo's mouth
- never receives the praise sentence: "Great learning! You explored 5 letters."
  stays in the speech bubble, because appending it to the letter line pushed
  the last letter of every lesson (E, J, O, T, Z) onto the device voice
- picks a natural English voice when one is installed
  (`Emma`, `Ava`, `Aria`, `Samantha`, `Karen`, `Jenny`, `Google US English`)

Audio is always started by a tap; nothing autoplays. `BuddyVoice.stop()` stops
both layers, and a new sentence stops the previous one, so two clips never
overlap.

## Regenerating

Requires Python and the `edge-tts` package:

```bash
pip install edge-tts
python tool/generate_voice.py
```

The script writes both `assets/voice/*.mp3` and `lib/voice_clips.dart`. Change
`VOICE` at the top to use a different voice (for example `en-US-AnaNeural` for
a child voice), then rebuild. Clips that already exist are kept; delete the
folder to force a full regeneration. Generation runs four requests at a time
and takes about a minute.

Keep new lines short (two to five words). Short sentences read by a person sound
natural; long sentences are what make synthetic speech sound like a machine.

## Licence note

The recordings are generated with Microsoft's neural TTS through the
`edge-tts` client. For an academic prototype that is acceptable, but the
service's terms for redistributing generated audio are not a standard content
licence. If the app is ever published, regenerate through the paid Azure Speech
service (same voices, clear commercial terms) or record a human narrator with a
signed release. The code does not depend on either: only the MP3 files and the
mapping would change.

## Coverage test

Open any module and check the network panel: the app requests
`assets/assets/voice/<hash>.mp3` for the learning lines and only falls back to
TTS for dynamic sentences. The "Preview Bobo's voice" button in the settings
sheet plays a bundled clip, so the difference is easy to demonstrate.

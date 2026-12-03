"""Generate the bundled voice clips for AutiLearn.

The learning content is pre-rendered so the app never depends on the device's
robotic text-to-speech. The voice is a multilingual neural voice with a
natural, conversational prosody, and every sentence is deliberately short so
it sounds like a person speaking to a child, not a narrator reading a script.

Requires: pip install edge-tts
Run:      python tool/generate_voice.py
Output:   assets/voice/*.mp3 and lib/voice_clips.dart
"""
import asyncio
import hashlib
import json
import os

import edge_tts

# Emma: cheerful, clear, conversational. Rate is almost neutral (-2%) and the
# pitch is untouched, which avoids the "AI tilt" of raised, sing-song speech.
VOICE = "en-US-EmmaMultilingualNeural"
RATE = "-2%"
PITCH = "+0Hz"

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(ROOT, "assets", "voice")
DART_FILE = os.path.join(ROOT, "lib", "voice_clips.dart")
os.makedirs(OUT_DIR, exist_ok=True)

LETTER_NAMES = {
    "A": "Ay", "B": "Bee", "C": "See", "D": "Dee", "E": "Ee", "F": "Ef",
    "G": "Jee", "H": "Aitch", "I": "Eye", "J": "Jay", "K": "Kay", "L": "El",
    "M": "Em", "N": "En", "O": "Oh", "P": "Pee", "Q": "Cue", "R": "Ar",
    "S": "Ess", "T": "Tee", "U": "You", "V": "Vee", "W": "Double you",
    "X": "Ex", "Y": "Why", "Z": "Zee",
}

LETTER_ITEMS = [
    ("A", "apple"), ("B", "ball"), ("C", "cat"), ("D", "dog"), ("E", "egg"),
    ("F", "fish"), ("G", "grapes"), ("H", "hat"), ("I", "ice cream"),
    ("J", "juice"), ("K", "kite"), ("L", "lion"), ("M", "moon"), ("N", "nest"),
    ("O", "orange"), ("P", "pig"), ("Q", "queen"), ("R", "rabbit"),
    ("S", "sun"), ("T", "tree"), ("U", "umbrella"), ("V", "van"),
    ("W", "whale"), ("X", "x-ray"), ("Y", "yo-yo"), ("Z", "zebra"),
]

NUMBER_WORDS = ["zero", "one", "two", "three", "four", "five", "six",
                "seven", "eight", "nine", "ten"]

SHAPES = [
    ("Circle", "A circle is round and purple."),
    ("Triangle", "A triangle has three sides. It is pink."),
    ("Square", "A square has four equal sides. It is blue."),
    ("Rectangle", "A rectangle has four sides. It is green."),
    ("Star", "A star has five points. It is yellow."),
    ("Oval", "An oval is round and long. It is orange."),
]

ANIMALS = [
    ("Panda", "A panda is black and white."),
    ("Lion", "A lion has a big mane."),
    ("Elephant", "An elephant has a long trunk."),
    ("Rabbit", "A rabbit has long ears."),
    ("Fish", "A fish can swim in water."),
    ("Penguin", "A penguin is a bird that cannot fly."),
    ("Bear", "A bear has thick fur and strong paws."),
]

GROUP_TITLES = [
    "Letters A – E", "Letters F – J", "Letters K – O",
    "Letters P – T", "Letters U – Z",
]

# Every line the app speaks. Kept short on purpose: two or three words read by
# a person sound natural; long sentences sound like a machine.
FIXED = [
    "Good job!",
    "Well done!",
    "Nice work!",
    "You did it!",
    "Try again.",
    "Let's try again.",
    "Almost!",
    "Look here.",
    "Listen.",
    "Again.",
    "One more.",
    "All done!",
    "Great counting!",
    "Let's start.",
    "I will help you.",
    "One step at a time.",
    "Count slowly.",
    "First, count. Then choose.",
    "Step one. Count. Step two. Choose.",
    "Draw a line.",
    "Let's count.",
    "Let's write.",
    "Let's meet the numbers.",
    "Let's match three pairs.",
    "Let's match three more pairs.",
    "Amazing! You matched them all.",
    "Trace the pale letter.",
    "Count, then trace.",
    "The basket is empty.",
    "Add more.",
    "Too many. Take one out.",
    "Hello. I am Rexy.",
    "Hello. I am Bleep.",
    "I am here with you.",
    "Let's start. I will help you.",
    "Let's start. One step at a time.",
    "Voice instructions are on.",
    "Amazing! You explored the whole alphabet!",
    "Hello! Let us learn together, one step at a time.",
    "Tap the circle.",
    "Tap the yellow star.",
    "Tap the lion.",
    "Find the fish.",
    "Hello! Let us learn together!",
    "Hello, friend.",
    "Pick one.",
    "Circle",
    "Triangle",
    "Square",
    "Rectangle",
    "Star",
    "Oval",
    "Panda",
    "Lion",
    "Elephant",
    "Rabbit",
    "Fish",
    "Penguin",
    "Bear",
]


def build_pairs():
    pairs = []

    def add(key, spoken):
        pairs.append((key, spoken))

    for letter, word in LETTER_ITEMS:
        name = LETTER_NAMES[letter]
        spoken_word = word[0].upper() + word[1:]
        add(f"{letter}. {letter} is for {word}.",
            f"{name}. {name} is for {spoken_word}.")
        add(letter, f"{name}.")

    for n, word in enumerate(NUMBER_WORDS):
        add(word, f"{word[0].upper()}{word[1:]}.")
        add(f"{word}. {n}.", f"{word[0].upper()}{word[1:]}.")

    for name, description in SHAPES + ANIMALS:
        add(f"{name}. {description}", f"{name}. {description}")

    for title in GROUP_TITLES:
        add(f"Let\u2019s learn {title.lower()}!",
            f"Let\u2019s learn {title.lower()}!")

    for text in FIXED:
        add(text, text)

    fruits = [
        ("apple", "apples"), ("banana", "bananas"),
        ("strawberry", "strawberries"), ("orange", "oranges"),
        ("grape", "grapes"), ("mango", "mangoes"),
    ]
    for singular, plural in fruits:
        for n in range(1, 11):
            noun = singular if n == 1 else plural
            word = NUMBER_WORDS[n]
            add(f"Put {word} {noun} in the basket.",
                f"Put {word} {noun} in the basket.")
        add(f"How many {plural}?", f"How many {plural}?")

    for word in NUMBER_WORDS:
        add(f"Trace the number {word}.", f"Trace the number {word}.")

    # de-duplicate by key, keeping the first
    seen = {}
    for key, spoken in pairs:
        seen.setdefault(key, spoken)
    return seen


async def synth(text, out_path):
    communicate = edge_tts.Communicate(text, VOICE, rate=RATE, pitch=PITCH)
    await communicate.save(out_path)


async def main():
    pairs = build_pairs()
    mapping = {}
    sem = asyncio.Semaphore(4)
    done = 0

    async def one(key, spoken):
        nonlocal done
        digest = hashlib.md5(key.encode("utf-8")).hexdigest()[:12]
        filename = f"{digest}.mp3"
        path = os.path.join(OUT_DIR, filename)
        if not os.path.exists(path) or os.path.getsize(path) < 1000:
            async with sem:
                for attempt in range(3):
                    try:
                        await synth(spoken, path)
                        break
                    except Exception:
                        await asyncio.sleep(1.5 * (attempt + 1))
        mapping[key] = f"assets/voice/{filename}"
        done += 1
        if done % 10 == 0:
            print(f"{done}/{len(pairs)}")

    await asyncio.gather(*(one(k, v) for k, v in sorted(pairs.items())))

    lines = [
        "// GENERATED by tool/generate_voice.py — do not edit by hand.",
        "// Neural voice: " + VOICE,
        "",
        "const Map<String, String> voiceClips = {",
    ]
    for key in sorted(mapping):
        lines.append(f"  {json.dumps(key)}: {json.dumps(mapping[key])},")
    lines.append("};")
    lines.append("")
    with open(DART_FILE, "w", encoding="utf-8") as fh:
        fh.write("\n".join(lines))

    total = sum(os.path.getsize(os.path.join(OUT_DIR, f))
                for f in os.listdir(OUT_DIR))
    print(f"generated {len(mapping)} clips, {total/1e6:.2f} MB")


if __name__ == "__main__":
    asyncio.run(main())

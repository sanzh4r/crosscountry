#!/usr/bin/env python3
"""Generates app icon candidates and parts with PixelLab into art/icon. Skips what is already there.

    python3 art/icon_generate.py            # everything missing
    python3 art/icon_generate.py jump-1     # only these labels
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "tools"))
import pixellab as pl  # noqa: E402

OUT = Path(__file__).resolve().parent / "icon"
LOOK = ("16-bit pixel art, bold simple shapes, strong readable silhouette, limited palette of deep purple, "
        "magenta, burnt orange, warm cream and teal, crisp clean pixels, no text, no letters, no border")


def image(size, text, seed, transparent=False):
    body = {"description": f"{text}, {LOOK}", "image_size": {"width": size, "height": size}, "view": "side",
            "detail": "highly detailed", "seed": seed}
    if transparent:
        body["no_background"] = True
    return "/create-image-pixen", body


JUMP = ("square mobile game app icon, a motocross rider on a dirt bike caught mid-air in a huge jump, strict side "
        "view facing right, front wheel raised, dark silhouette with teal helmet and suit catching orange rim light, "
        "directly in front of an enormous round setting sun that fills most of the picture, deep purple sky with a "
        "few magenta cloud bands, the dark crest of a sand dune along the bottom with a spray of dust, rider large "
        "and centred")
HELMET = ("square mobile game app icon, close-up portrait of a motocross rider's head and shoulders in three-quarter "
          "view, teal full-face helmet with cream stripe and peak, big dark goggles reflecting an orange desert "
          "sunset with a tiny sun and mesas, deep purple and magenta sunset sky behind, heroic and iconic, centred, "
          "fills the picture")
RIDER = ("game sprite of an off-road motocross rider on a dirt bike in mid-air, strict side view facing right, bike "
         "tilted nose-up about thirty degrees with the front wheel high, rider standing on the pegs leaning back, "
         "teal and cream racing suit, teal helmet with dark visor, orange bike frame, knobby tyres, both wheels "
         "fully visible, large, fills the picture")

# Second round: the helmet seen straight on, and the jump with a cleaner sky; both to the picture's edges.
FRONT = ("square mobile game app icon artwork filling the whole picture to every edge, front view close-up of a "
         "motocross rider's full-face helmet, perfectly symmetrical and centred, teal helmet with a cream stripe "
         "over the top and a short peak, large one-piece goggles whose orange mirrored lens reflects a desert "
         "sunset with a small round sun and mesa silhouettes, dark chin guard, plain deep purple to magenta sunset "
         "sky behind, heroic and iconic, plain unmarked helmet with no logo, no frame, no rounded corners")
LEAP = ("square mobile game app icon artwork filling the whole picture to every edge, a motocross rider on a dirt "
        "bike in mid-air, strict side view facing right, bike tilted nose-up, teal helmet and teal and cream suit, "
        "orange bike, drawn large across the centre in front of one enormous perfectly round cream and orange "
        "setting sun, plain deep purple sky with two thin magenta cloud bands, a low dark dune along the bottom "
        "edge with a little dust, no frame, no rounded corners")

ASSETS = {
    "front-1": image(128, FRONT, 8401), "front-2": image(128, FRONT, 8402), "front-3": image(128, FRONT, 8403),
    "leap-1": image(128, LEAP, 8501), "leap-2": image(128, LEAP, 8502), "leap-3": image(128, LEAP, 8503),
    "jump-1": image(128, JUMP, 8101), "jump-2": image(128, JUMP, 8102), "jump-3": image(128, JUMP, 8103),
    "helmet-1": image(128, HELMET, 8201), "helmet-2": image(128, HELMET, 8202),
    "rider-1": image(128, RIDER, 8301, True), "rider-2": image(128, RIDER, 8302, True),
}


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for label in sys.argv[1:] or list(ASSETS):
        if (OUT / f"{label}.png").exists():
            print(label, "exists")
            continue
        endpoint, body = ASSETS[label]
        try:
            print(label, pl.generate(endpoint, body, OUT, label, expect=4), flush=True)
        except pl.PixelLabError as e:
            print(label, "FAILED", str(e)[:400], flush=True)
    print(f"booked {pl.spent()} of {pl.CAP}")


if __name__ == "__main__":
    main()

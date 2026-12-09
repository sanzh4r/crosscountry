#!/usr/bin/env python3
"""Generates the Dune dusk raw art with PixelLab. Skips anything already in art/raw.

    python3 art/generate.py            # everything missing
    python3 art/generate.py bike sky   # only these labels
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "tools"))
import pixellab as pl  # noqa: E402

RAW = Path(__file__).resolve().parent / "raw"
STYLE = "16-bit pixel art, warm desert dusk light, limited palette of deep purple, magenta, burnt orange and sand"


def pixen(w, h, text, seed, transparent=False):
    body = {"description": f"{text}, {STYLE}", "image_size": {"width": w, "height": h}, "view": "side",
            "detail": "highly detailed", "seed": seed}
    if transparent:
        body["no_background"] = True
    return "/create-image-pixen", body


ASSETS = {
    "bike": pixen(64, 64, "game sprite of an off-road motocross rider on a dirt bike, strict side view facing right, "
                  "rider crouched in racing stance, teal and cream racing suit, teal helmet with dark visor, "
                  "knobby tyres, orange bike frame, both wheels fully visible on the ground line, "
                  "clean readable silhouette", 5101, True),
    "crash": pixen(64, 64, "game sprite of a motocross rider in teal and cream suit and teal helmet tumbling "
                   "head over heels in the air beside his fallen orange dirt bike, comic crash pose, dust, "
                   "side view", 5102, True),
    "sky": pixen(640, 360, "side-scrolling game sky backdrop only, deep purple sky with magenta and orange cloud "
                 "bands, huge low setting sun sitting on a hazy flat horizon in the lower third, glowing haze below "
                 "the horizon, no mountains, no ground objects, no characters, no text", 5103),
    "mesas": pixen(512, 128, "long horizontal strip of distant flat-topped desert mesas and rock buttes in hazy "
                   "dusty purple-brown silhouette with soft orange rim light, base of the strip is a straight line "
                   "at the bottom edge, parallax background layer for a side-scrolling game", 5104, True),
    "rocks": pixen(512, 128, "long horizontal strip of dark foreground desert boulders, saguaro cacti, dry bushes "
                   "and a broken fence post, deep maroon and dark purple silhouettes with orange rim light, base of "
                   "the strip is a straight line at the bottom edge, parallax layer for a side-scrolling game",
                   5105, True),
    "sand": pixen(64, 64, "seamless tileable texture of packed desert sand and small pebbles seen in cross-section, "
                  "orange-brown with darker specks, flat even pattern, no horizon, no objects", 5106),
    "rock": pixen(64, 64, "seamless tileable texture of layered red sandstone rock strata in cross-section, "
                  "cracks and bands, flat even pattern, no horizon, no objects", 5107),
    "cactus": pixen(64, 96, "game prop, a tall saguaro cactus with two arms, standing on the bottom edge", 5108, True),
    "skull": pixen(32, 32, "game prop, a sun-bleached cattle skull with horns lying on sand", 5109, True),
    "bush": pixen(48, 32, "game prop, a dry tumbleweed desert bush", 5110, True),
    "barrel": pixen(32, 32, "game prop, a rusty dented oil barrel standing upright", 5111, True),
    "gate": pixen(128, 128, "game prop, a motocross finish line arch made of two wooden poles with a black and "
                  "white chequered banner stretched between them at the top, bunting flags, no text, no letters, "
                  "poles standing on the bottom edge", 5112, True),
}


def backdrop(text, seed):
    """A 640x400 far backdrop for one scenery; its colours become that scenery's whole palette."""
    body = {"description": "far sky backdrop painting for a side-scrolling motocross game, " + text +
            ", no cacti, no foreground objects, no characters, no text, 16-bit pixel art, crisp clean pixels",
            "image_size": {"width": 640, "height": 400}, "view": "side", "detail": "highly detailed", "seed": seed}
    return "/create-image-pixen", body


BACKDROPS = {
    "flats": "desert badlands at high noon, clear turquoise blue sky fading to pale cream near the horizon, a few "
             "small bright white cumulus clouds, small white-hot sun high in the sky, only tiny very distant pale "
             "hazy mesas and buttes low along the horizon in soft blue-grey and dusty pink, no large or dark rock "
             "formations, wide empty flat bleached pale salt-flat desert floor with shimmering heat haze filling "
             "the lower third, cohesive limited palette of turquoise, pale cream, sandy yellow and terracotta",
    "twilight": "desert at twilight just after sunset, no sun, deep teal upper sky fading through violet to a thin "
                "glowing band of hot pink and orange on the horizon, a few first stars and a thin crescent moon, "
                "long thin dark violet cloud streaks, only tiny very distant hazy mesas and buttes low along the "
                "horizon in dusky violet, no large or dark rock formations, wide empty flat desert floor in dusky "
                "mauve with soft haze filling the lower third, cohesive limited palette of deep teal, violet, hot "
                "pink and dusty mauve",
    "mesa": "red rock canyon country in golden morning light, warm golden yellow sky with towering peach and cream "
            "cumulus clouds, pale sun disc glowing through haze left of centre, only very distant tiers of hazy "
            "flat-topped mesas low along the horizon in rose and rust red, no large or dark rock formations, wide "
            "empty flat warm ochre desert floor with soft golden dust haze filling the lower third, cohesive "
            "limited palette of golden yellow, peach, rust red and cream",
    "night": "desert at night, deep indigo and navy sky full of stars with a soft milky way band, big bright pale "
             "full moon right of centre, a last thin strip of orange afterglow on the horizon, only tiny very "
             "distant mesas and buttes low along the horizon as dark blue silhouettes, no large rock formations, "
             "wide empty flat moonlit desert floor in pale slate blue with soft haze filling the lower third, "
             "cohesive limited palette of navy, indigo, slate blue and a touch of burnt orange",
}
# Second try at the canyon sky: the first two grew rock overhangs across the top of the picture.
ASSETS["backdrop-mesa-3"] = backdrop(BACKDROPS["mesa"] + ", open unobstructed sky across the whole top half, "
                                     "no rock overhangs, no cave ceiling, no floating rocks, no cliffs at the "
                                     "image edges, no boulders in the foreground", 6341)
ASSETS["backdrop-mesa-4"] = backdrop(BACKDROPS["mesa"] + ", open unobstructed sky across the whole top half, "
                                     "no rock overhangs, no cave ceiling, no floating rocks, no cliffs at the "
                                     "image edges, no boulders in the foreground", 6342)
for _name, _text in BACKDROPS.items():
    for _k in (1, 2):
        ASSETS[f"backdrop-{_name}-{_k}"] = backdrop(_text, 6300 + 10 * list(BACKDROPS).index(_name) + _k)

# The cut face of the kicker ramp: a flat wall that the game masks with the ramp's curve.
for _k in (1, 2):
    ASSETS[f"kicker-{_k}"] = pixen(
        224, 96, "flat front view of the side wall of a motocross freestyle stunt ramp, weathered wooden planks "
        "braced with thick diagonal timber cross-beams and upright posts, rusty steel bolts and brackets, the wall "
        "fills the whole picture to every edge, evenly lit, no sky, no ground, no perspective, no characters, "
        "no text", 7200 + _k)


def main():
    wanted = sys.argv[1:] or list(ASSETS)
    RAW.mkdir(parents=True, exist_ok=True)
    for label in wanted:
        if (RAW / f"{label}.png").exists():
            print(label, "exists")
            continue
        endpoint, body = ASSETS[label]
        try:
            print(label, pl.generate(endpoint, body, RAW, label, expect=4))
        except pl.PixelLabError as e:
            print(label, "FAILED", str(e)[:400])
    print(f"booked {pl.spent()} of {pl.CAP}")


if __name__ == "__main__":
    main()

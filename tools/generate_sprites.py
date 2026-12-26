"""Generate crisp 30x30 placeholder pixel sprites (+ 60x42 2x1 cart barricade)
and an upscaled visual contact sheet for Prototype 01.

Usage:
    python tools/generate_sprites.py
"""

from __future__ import annotations

import os
from pathlib import Path
from typing import Iterable, Tuple

from PIL import Image, ImageDraw

RGBA = Tuple[int, int, int, int]

REPO_ROOT = Path(__file__).resolve().parent.parent
OUT_DIR = REPO_ROOT / "assets" / "sprites"
CONTACT_SHEET_ENV = os.environ.get("SPRITE_CONTACT_SHEET", "").strip()

OUTLINE: RGBA = (11, 17, 32, 255)  # #0b1120
TRANS: RGBA = (0, 0, 0, 0)


def hex_rgba(code: str, alpha: int = 255) -> RGBA:
    c = code.lstrip("#")
    return (int(c[0:2], 16), int(c[2:4], 16), int(c[4:6], 16), alpha)


def new_canvas(w: int = 30, h: int = 30) -> Image.Image:
    return Image.new("RGBA", (w, h), TRANS)


def px(img: Image.Image, x: int, y: int, color: RGBA | str) -> None:
    if isinstance(color, str):
        color = hex_rgba(color)
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), color)


def rect(img: Image.Image, x0: int, y0: int, x1: int, y1: int, color: RGBA | str) -> None:
    if isinstance(color, str):
        color = hex_rgba(color)
    d = ImageDraw.Draw(img)
    d.rectangle((x0, y0, x1, y1), fill=color)


def poly(img: Image.Image, pts: Iterable[Tuple[int, int]], color: RGBA | str) -> None:
    if isinstance(color, str):
        color = hex_rgba(color)
    d = ImageDraw.Draw(img)
    d.polygon(list(pts), fill=color)


def line(img: Image.Image, x0: int, y0: int, x1: int, y1: int, color: RGBA | str, width: int = 1) -> None:
    if isinstance(color, str):
        color = hex_rgba(color)
    d = ImageDraw.Draw(img)
    d.line((x0, y0, x1, y1), fill=color, width=width)


def ellipse(img: Image.Image, x0: int, y0: int, x1: int, y1: int, color: RGBA | str) -> None:
    if isinstance(color, str):
        color = hex_rgba(color)
    d = ImageDraw.Draw(img)
    d.ellipse((x0, y0, x1, y1), fill=color)


def add_outline(img: Image.Image, color: RGBA = OUTLINE) -> Image.Image:
    """Adds a crisp 1px 4-connected dark outline around all opaque pixels."""
    out = img.copy()
    w, h = img.size
    src = img.load()
    dst = out.load()
    for y in range(h):
        for x in range(w):
            if src[x, y][3] > 0:
                continue
            for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                if 0 <= nx < w and 0 <= ny < h and src[nx, ny][3] > 180:
                    dst[x, y] = color
                    break
    return out


# ---------------------------------------------------------------------------
# CREW (30x30, facing down-right 3/4 toward Front Street)
# ---------------------------------------------------------------------------

def make_crew_manager() -> Image.Image:
    """Manager: Upright tactical stride, WonMart cap, raised baton up-right, intercom radio."""
    img = new_canvas(30, 30)

    # Back arm raised holding Security Baton high up-right
    rect(img, 17, 13, 20, 15, "#2563eb")  # sleeve
    rect(img, 19, 11, 21, 13, "#fcd9b6")  # raised fist
    # Baton shaft angled up-right (handle dark, steel tip glowing silver)
    line(img, 20, 11, 26, 4, "#334155", width=2)
    line(img, 22, 9, 26, 4, "#cbd5e1", width=1)
    px(img, 26, 3, "#f8fafc")  # tip highlight
    px(img, 25, 4, "#e2e8f0")
    px(img, 20, 12, "#1e293b")  # baton guard
    px(img, 19, 10, "#94a3b8")

    # Back leg (trailing left)
    poly(img, [(9, 19), (12, 19), (11, 25), (8, 25)], "#1e293b")
    rect(img, 8, 25, 11, 26, "#0f172a")
    rect(img, 8, 26, 12, 27, "#334155")  # boot
    px(img, 11, 26, "#475569")

    # Front leg (stepping right)
    poly(img, [(14, 19), (17, 19), (19, 26), (16, 26)], "#334155")
    px(img, 15, 20, "#475569")
    rect(img, 16, 26, 20, 27, "#0f172a")  # boot
    rect(img, 16, 27, 21, 28, "#334155")
    px(img, 20, 27, "#64748b")

    # Belt
    rect(img, 10, 18, 17, 19, "#1e293b")
    rect(img, 14, 18, 15, 19, "#facc15")  # buckle

    # Torso: crisp white shirt under royal-blue WonMart vest
    poly(img, [(10, 12), (17, 12), (18, 18), (9, 18)], "#1d4ed8")
    rect(img, 11, 12, 16, 17, "#2563eb")  # main vest
    rect(img, 13, 12, 15, 17, "#38bdf8")  # light shirt/vest stripe
    px(img, 14, 12, "#f8fafc")  # collar V
    px(img, 15, 13, "#facc15")  # gold name tag
    px(img, 16, 13, "#facc15")
    # Vest highlight & dark side
    rect(img, 10, 13, 10, 17, "#1e40af")
    px(img, 12, 14, "#60a5fa")

    # Front arm bent holding Store Intercom radio
    poly(img, [(7, 13), (10, 13), (10, 17), (8, 17)], "#e2e8f0")  # shirt sleeve
    rect(img, 7, 16, 9, 18, "#fcd9b6")  # hand
    rect(img, 6, 14, 8, 17, "#334155")  # intercom body
    px(img, 7, 15, "#38bdf8")  # radio screen glow
    line(img, 6, 13, 6, 11, "#64748b")  # antenna
    px(img, 6, 10, "#94a3b8")

    # Head (facing down-right)
    rect(img, 11, 6, 17, 11, "#fcd9b6")
    rect(img, 11, 7, 12, 11, "#eab387")  # jaw/back shade
    px(img, 15, 8, "#0f172a")  # eye
    px(img, 17, 8, "#0f172a")  # far eye
    px(img, 15, 7, "#1e293b")  # brow
    px(img, 17, 7, "#1e293b")  # brow
    px(img, 16, 10, "#c27c53")  # determined mouth

    # Hair peeking under cap
    rect(img, 10, 6, 11, 9, "#3b2314")
    px(img, 11, 6, "#3b2314")

    # WonMart Cap with visor facing right
    rect(img, 10, 4, 17, 6, "#0284c7")
    rect(img, 11, 3, 16, 4, "#38bdf8")  # crown highlight
    rect(img, 14, 5, 20, 6, "#0369a1")  # long visor forward-right
    rect(img, 15, 6, 19, 6, "#075985")  # visor underside
    px(img, 15, 4, "#facc15")  # gold WonMart cap pin

    return add_outline(img)


def make_crew_sparks() -> Image.Image:
    """Sparks: Chunky braced forklift-bot tank, amber beacon, glowing cyan visor, heavy bumper ram."""
    img = new_canvas(30, 30)

    # Top amber beacon stalk & lamp
    rect(img, 12, 6, 13, 8, "#64748b")
    rect(img, 11, 3, 14, 6, "#f59e0b")
    rect(img, 12, 3, 13, 4, "#fef08a")  # glowing cap

    # Broad caterpillar treads (left rear + right front in 3/4)
    # Left tread
    poly(img, [(4, 21), (13, 21), (13, 27), (5, 27)], "#1e293b")
    rect(img, 5, 23, 12, 26, "#334155")
    for wx in (6, 9, 11):
        px(img, wx, 25, "#94a3b8")
    # Right tread (slightly lower for 3/4 depth)
    poly(img, [(13, 22), (22, 22), (22, 28), (13, 28)], "#0f172a")
    rect(img, 14, 24, 21, 27, "#334155")
    for wx in (15, 18, 20):
        px(img, wx, 26, "#94a3b8")

    # Lower steel chassis block
    poly(img, [(6, 17), (19, 17), (21, 23), (5, 23)], "#64748b")
    rect(img, 6, 18, 18, 21, "#94a3b8")
    rect(img, 6, 17, 10, 22, "#475569")  # left shaded side
    # Hazard stripe along lower waist
    for hx in range(11, 19, 2):
        px(img, hx, 21, "#facc15")
        px(img, hx + 1, 21, "#1e293b")

    # Bulky burnt-orange forklift torso (3/4 box)
    poly(img, [(5, 9), (18, 9), (20, 17), (5, 17)], "#ea580c")
    rect(img, 5, 10, 9, 17, "#c2410c")  # shaded side
    rect(img, 10, 9, 18, 16, "#f97316")  # main front orange
    rect(img, 10, 8, 17, 9, "#fdba74")  # top bevel highlight
    # Rivets
    px(img, 6, 11, "#fdba74")
    px(img, 6, 15, "#7c2d12")
    px(img, 18, 10, "#fdba74")
    px(img, 18, 15, "#9a3412")

    # Curved glowing cyan LED screen visor facing down-right
    rect(img, 11, 11, 18, 15, "#0f172a")
    rect(img, 12, 12, 17, 14, "#06b6d4")
    rect(img, 12, 12, 16, 12, "#67e8f9")  # visor shine
    # Friendly robot eyes
    px(img, 13, 13, "#ecfeff")
    px(img, 16, 13, "#ecfeff")

    # Back manipulator arm (stubby clamp left)
    rect(img, 3, 13, 5, 17, "#475569")
    rect(img, 2, 16, 4, 18, "#94a3b8")

    # Heavy Hydraulic Bumper Ram projecting front-right!
    line(img, 19, 18, 22, 18, "#cbd5e1", width=2)  # piston upper
    line(img, 19, 21, 22, 21, "#94a3b8", width=2)  # piston lower
    poly(img, [(22, 14), (26, 15), (27, 23), (22, 23)], "#64748b")
    rect(img, 23, 15, 25, 22, "#cbd5e1")  # steel face
    # Bold yellow bumper bars
    rect(img, 25, 16, 26, 17, "#facc15")
    rect(img, 25, 19, 26, 20, "#facc15")
    px(img, 24, 15, "#f8fafc")  # corner glint

    return add_outline(img)


def make_crew_pip() -> Image.Image:
    """Pip: Nimble, shorter, leaning-back aiming pose with flared purple apron & slingshot + tin can."""
    img = new_canvas(30, 30)

    # Fluttering purple apron sash trailing back-left
    poly(img, [(9, 18), (6, 20), (4, 19), (5, 22), (8, 21)], "#9333ea")
    px(img, 4, 21, "#c084fc")

    # Rear planted leg (braced back)
    poly(img, [(10, 21), (12, 21), (9, 26), (7, 26)], "#334155")
    rect(img, 6, 26, 10, 27, "#1e293b")
    px(img, 9, 26, "#475569")

    # Front popped/bent leg (kinetic leaning-back pose!)
    poly(img, [(13, 20), (16, 20), (17, 22), (14, 23)], "#475569")  # knee bent up
    poly(img, [(16, 22), (17, 22), (15, 25), (13, 25)], "#334155")  # shin angled back
    rect(img, 14, 25, 18, 26, "#1e293b")  # lifted sneaker
    px(img, 17, 25, "#e2e8f0")  # white toe cap

    # Leaning-back torso in white shirt + vivid flared purple WonMart apron
    poly(img, [(11, 13), (15, 13), (14, 21), (8, 21)], "#7e22ce")
    poly(img, [(11, 14), (15, 14), (15, 21), (9, 21)], "#a855f7")  # flared bright purple
    rect(img, 10, 15, 14, 18, "#9333ea")
    rect(img, 11, 17, 13, 19, "#c084fc")  # pocket highlight
    # White apron strap + shirt shoulder
    px(img, 11, 13, "#f8fafc")
    px(img, 14, 13, "#f8fafc")
    px(img, 10, 14, "#e2e8f0")

    # Back arm pulled back drawing slingshot elastic
    line(img, 12, 14, 14, 16, "#fcd9b6", width=2)
    # Silver tin can ammo loaded in slingshot pouch (with dark rim for contrast)
    rect(img, 14, 14, 16, 16, "#475569")
    rect(img, 14, 14, 15, 15, "#cbd5e1")
    px(img, 15, 14, "#f8fafc")  # tin can highlight

    # Front arm extended forward-right gripping wooden slingshot
    line(img, 15, 14, 20, 14, "#e2e8f0", width=2)  # sleeve
    rect(img, 20, 13, 21, 15, "#fcd9b6")  # hand

    # Wooden Y-shaped Hardware Slingshot
    line(img, 21, 16, 22, 14, "#78350f", width=2)  # handle
    line(img, 22, 14, 23, 10, "#92400e", width=1)  # upper fork
    line(img, 22, 14, 25, 13, "#b45309", width=1)  # lower/front fork
    px(img, 23, 9, "#d97706")
    px(img, 25, 12, "#d97706")
    # Pulled elastic bands back to tin can!
    line(img, 23, 10, 15, 15, "#fef08a", width=1)
    line(img, 25, 13, 15, 15, "#fde047", width=1)

    # Head tilted back slightly looking down-right
    rect(img, 9, 8, 15, 13, "#fcd9b6")
    px(img, 9, 9, "#eab387")
    px(img, 13, 10, "#0f172a")  # focused eye
    px(img, 15, 10, "#0f172a")  # squinting far eye
    px(img, 14, 12, "#c27c53")  # grin

    # Messy auburn/copper hair with bouncy tuft!
    poly(img, [(8, 8), (11, 5), (15, 6), (16, 9), (9, 9)], "#9a3412")
    poly(img, [(9, 6), (13, 4), (16, 6), (15, 8), (10, 8)], "#c2410c")
    px(img, 8, 5, "#ea580c")  # spiky tuft sticking up-left
    px(img, 7, 6, "#c2410c")
    px(img, 11, 5, "#fb923c")  # hair highlight
    px(img, 13, 6, "#38bdf8")  # crooked headband clip

    return add_outline(img)


# ---------------------------------------------------------------------------
# ENEMIES (30x30, facing down-left 3/4 toward WonMart)
# ---------------------------------------------------------------------------

def make_enemy_stalker() -> Image.Image:
    """Chitin Stalker: Hunched predatory lunge, high scythe-claw, crimson dorsal spines."""
    img = new_canvas(30, 30)

    # Rear legs (splayed back-right)
    line(img, 18, 18, 24, 22, "#4a044e", width=2)
    line(img, 24, 22, 26, 27, "#581c87", width=2)
    line(img, 16, 20, 20, 24, "#4a044e", width=2)
    line(img, 20, 24, 21, 28, "#3b0764", width=1)

    # Arched high chitin carapace body
    poly(img, [(9, 14), (14, 8), (22, 10), (24, 17), (18, 20), (11, 19)], "#701a75")
    poly(img, [(11, 13), (15, 9), (21, 11), (22, 15), (14, 16)], "#a21caf")
    poly(img, [(14, 10), (19, 10), (20, 13), (14, 13)], "#d946ef")  # glossy shell ridge
    # Crimson dorsal spines arcing over back!
    poly(img, [(13, 9), (14, 5), (16, 9)], "#e11d48")
    poly(img, [(16, 10), (18, 6), (19, 10)], "#f43f5e")
    poly(img, [(19, 11), (22, 8), (22, 12)], "#e11d48")
    px(img, 14, 5, "#fda4af")
    px(img, 18, 6, "#fda4af")

    # Lower sweeping claw (front-left near ground)
    line(img, 11, 19, 8, 22, "#581c87", width=2)
    poly(img, [(8, 21), (3, 22), (4, 24), (8, 23)], "#e11d48")
    px(img, 3, 22, "#fda4af")

    # Front leg bracing down
    line(img, 13, 20, 11, 25, "#4a044e", width=2)
    line(img, 11, 25, 10, 28, "#581c87", width=1)

    # Signature high raised sickle SCYTHE-CLAW slashing overhead!
    line(img, 11, 14, 9, 8, "#581c87", width=2)
    poly(img, [(9, 8), (6, 3), (3, 6), (2, 11), (5, 9), (7, 7)], "#f43f5e")
    line(img, 6, 3, 2, 11, "#fda4af", width=1)  # razor blade edge

    # Hunched alien head facing down-left
    poly(img, [(6, 14), (11, 12), (13, 17), (8, 19)], "#581c87")
    px(img, 8, 15, "#facc15")  # glowing amber eye
    px(img, 10, 15, "#fef08a")  # second eye
    # Mandibles snapping left
    px(img, 6, 17, "#f8fafc")
    px(img, 5, 18, "#cbd5e1")
    px(img, 7, 19, "#e2e8f0")

    return add_outline(img)


def make_enemy_skitterling() -> Image.Image:
    """Skitterling: Low sleek mid-sprint dash facing down-left, flat body, red eyes, rapid legs."""
    img = new_canvas(30, 30)

    # Rear kicked-back legs
    line(img, 20, 20, 25, 22, "#1a2e05", width=1)
    line(img, 25, 22, 27, 25, "#365314", width=1)
    line(img, 18, 22, 22, 25, "#1a2e05", width=1)
    line(img, 22, 25, 24, 27, "#365314", width=1)

    # Front reaching sprint legs
    line(img, 11, 22, 8, 25, "#1a2e05", width=2)
    line(img, 8, 25, 6, 27, "#365314", width=1)
    line(img, 14, 22, 12, 26, "#1a2e05", width=1)
    line(img, 12, 26, 11, 28, "#365314", width=1)

    # Low sleek aerodynamic segmented lime body tilted forward-left
    poly(img, [(6, 19), (12, 15), (21, 15), (25, 18), (21, 22), (10, 23)], "#4d7c0f")
    poly(img, [(7, 18), (13, 15), (20, 15), (22, 18), (10, 20)], "#84cc16")
    # Bright dorsal racing highlight + segments
    rect(img, 10, 16, 18, 17, "#bef264")
    px(img, 12, 16, "#ecfccb")
    line(img, 13, 15, 13, 21, "#3f6212", width=1)
    line(img, 17, 15, 17, 21, "#3f6212", width=1)

    # Pointed whip tail flaring up-right for speed silhouette!
    poly(img, [(22, 16), (27, 12), (24, 18)], "#65a30d")
    px(img, 27, 12, "#bef264")

    # Snapping front pincers & red compound eyes
    poly(img, [(6, 18), (2, 17), (5, 20)], "#e11d48")  # upper pincer
    poly(img, [(6, 21), (2, 22), (5, 22)], "#f43f5e")  # lower pincer
    rect(img, 7, 18, 8, 19, "#ef4444")  # big red compound eye
    px(img, 7, 18, "#fecaca")  # eye shine
    px(img, 10, 19, "#ef4444")  # secondary eye

    # Subtle motion streak pixels behind tail
    px(img, 27, 16, "#a3e635")
    px(img, 28, 17, "#65a30d")

    return add_outline(img)


def make_enemy_bile_tick() -> Image.Image:
    """Bile-Tick: Reared-back artillery spitter, huge glowing acid sac, lobbing acid glob."""
    img = new_canvas(30, 30)

    # Braced tick legs gripping ground
    line(img, 18, 19, 23, 23, "#064e3b", width=2)
    line(img, 23, 23, 25, 27, "#065f46", width=1)
    line(img, 15, 20, 18, 26, "#064e3b", width=2)
    line(img, 11, 20, 10, 27, "#064e3b", width=2)
    line(img, 9, 19, 6, 26, "#065f46", width=2)

    # HUGE swollen bulbous acid sac reared high on back-right!
    ellipse(img, 11, 5, 25, 19, "#15803d")
    ellipse(img, 12, 6, 24, 17, "#22c55e")
    ellipse(img, 14, 7, 22, 13, "#4ade80")
    # Glowing internal yellow-lime acid bubbles
    ellipse(img, 15, 8, 19, 12, "#bef264")
    px(img, 16, 9, "#fef9c3")  # bright specular
    ellipse(img, 20, 12, 22, 14, "#a3e635")
    px(img, 13, 14, "#86efac")
    # Dark organic carapace ribbing holding sac
    line(img, 12, 16, 22, 18, "#064e3b", width=1)
    px(img, 18, 6, "#14532d")
    px(img, 22, 8, "#14532d")

    # Dark armored front head tilted upward spitting left!
    poly(img, [(6, 15), (12, 14), (14, 20), (7, 21)], "#065f46")
    px(img, 9, 16, "#ef4444")  # eye
    # Glowing red spitting maw tilted up-left
    poly(img, [(5, 15), (8, 14), (7, 17), (5, 17)], "#ef4444")
    px(img, 6, 15, "#bef264")  # acid inside mouth

    # Lobbed airborne bright-lime acid glob + detached droplet trail!
    ellipse(img, 1, 5, 4, 8, "#84cc16")
    px(img, 2, 6, "#fef08a")  # bright core
    px(img, 4, 11, "#bef264")  # floating trail droplet (clear gap above maw)

    return add_outline(img)


def make_enemy_delivery_cart() -> Image.Image:
    """Haywire Delivery Cart: Heavy angled 3/4 armored rover, hazard plow, angry red AI bar."""
    img = new_canvas(30, 30)

    # Chunky dark wheels grounded along 3/4 angle
    # Back-right tire
    ellipse(img, 19, 21, 24, 26, "#0f172a")
    ellipse(img, 20, 22, 23, 25, "#334155")
    # Mid tire
    ellipse(img, 13, 23, 18, 28, "#0f172a")
    ellipse(img, 14, 24, 17, 27, "#475569")
    # Front-left tire
    ellipse(img, 6, 22, 10, 27, "#0f172a")
    ellipse(img, 7, 23, 9, 26, "#334155")

    # Bent rogue AI antenna on rear roof with glowing red tip
    line(img, 21, 9, 23, 5, "#64748b", width=1)
    line(img, 23, 5, 25, 4, "#94a3b8", width=1)
    px(img, 25, 3, "#ef4444")
    px(img, 26, 3, "#fca5a5")

    # Boxy steel cargo shell (3/4 perspective facing down-left)
    # Right side wall (shaded)
    poly(img, [(15, 11), (24, 9), (24, 20), (15, 23)], "#334155")
    # Side vent slats
    for vy in (13, 15, 17):
        line(img, 17, vy, 22, vy - 1, "#1e293b", width=1)
    # Top roof panel
    poly(img, [(7, 9), (16, 7), (24, 9), (15, 11)], "#94a3b8")
    line(img, 9, 9, 16, 8, "#cbd5e1", width=1)
    # Front armored face
    poly(img, [(6, 10), (15, 11), (15, 21), (6, 19)], "#64748b")
    rect(img, 7, 11, 14, 16, "#475569")

    # Angry glowing crimson Cyclops AI scanner visor!
    rect(img, 7, 12, 14, 15, "#0f172a")
    rect(img, 8, 13, 13, 14, "#ef4444")
    rect(img, 9, 13, 12, 13, "#fca5a5")
    # Tiny electric glitch sparks
    px(img, 15, 11, "#38bdf8")
    px(img, 16, 10, "#e0f2fe")

    # Heavy slanted front steel plow bumper with bold yellow/black hazard stripes!
    poly(img, [(3, 18), (15, 20), (16, 25), (3, 22)], "#475569")
    poly(img, [(3, 18), (15, 20), (15, 21), (3, 19)], "#cbd5e1")  # top edge glint
    for sx in range(4, 15, 3):
        px(img, sx, 20, "#facc15")
        px(img, sx + 1, 21, "#facc15")
        px(img, sx, 21, "#facc15")
        px(img, sx + 1, 22, "#0f172a")
        px(img, sx + 2, 22, "#0f172a")
        px(img, sx + 2, 23, "#0f172a")
    px(img, 2, 20, "#94a3b8")  # bumper blade corner

    return add_outline(img)


# ---------------------------------------------------------------------------
# DEFENSES (30x30 single-tile, 60x42 2x1 cart barricade)
# ---------------------------------------------------------------------------

def make_def_oil_slick() -> Image.Image:
    """Cooking-Oil & Soap Slick: flat 2:1 isometric puddle + glossy shine + soap bubbles + tipped jug."""
    img = new_canvas(30, 30)

    # Organic flat 2:1 isometric oil puddle centered around (15, 17)
    ellipse(img, 4, 13, 25, 22, "#92400e")  # dark caramel rim
    ellipse(img, 5, 14, 24, 21, "#d97706")  # amber oil base
    ellipse(img, 7, 15, 22, 20, "#f59e0b")  # golden oil inner
    # Irregular lobes so it looks spilled, not geometric
    ellipse(img, 2, 16, 8, 20, "#b45309")
    ellipse(img, 19, 14, 27, 19, "#b45309")
    ellipse(img, 9, 12, 18, 16, "#d97706")
    ellipse(img, 10, 19, 19, 23, "#b45309")
    # Glossy pale-yellow specular highlights
    line(img, 8, 16, 13, 15, "#fef08a", width=1)
    line(img, 14, 18, 19, 17, "#fde047", width=1)
    px(img, 12, 19, "#fef9c3")

    # Iridescent cyan/white soap-suds bubbles clustered on rim
    for bx, by, col in [
        (6, 15, "#e0f2fe"), (7, 14, "#67e8f9"), (5, 16, "#ffffff"),
        (18, 19, "#e0f2fe"), (19, 20, "#38bdf8"), (20, 19, "#ffffff"),
        (11, 13, "#bae6fd"), (23, 16, "#e0f2fe"), (24, 17, "#67e8f9"),
    ]:
        px(img, bx, by, col)

    # Small tipped yellow/cyan supermarket soap jug at upper-right rim
    poly(img, [(19, 10), (24, 8), (26, 11), (21, 13)], "#facc15")
    poly(img, [(19, 10), (21, 9), (22, 12), (20, 13)], "#06b6d4")  # label
    px(img, 18, 11, "#ef4444")  # red cap pouring!
    px(img, 18, 12, "#fde047")  # oil drip into puddle

    return add_outline(img, color=(52, 24, 8, 255))


def make_def_pallets() -> Image.Image:
    """Stacked Wooden Pallets (30x30 catalog/preview icon; board tile renders crate directly)."""
    img = new_canvas(30, 30)

    def draw_pallet_layer(cy: int) -> None:
        # Left face
        poly(img, [(4, cy), (15, cy + 5), (15, cy + 9), (4, cy + 4)], "#92400e")
        # Right face (darker)
        poly(img, [(15, cy + 5), (26, cy), (26, cy + 4), (15, cy + 9)], "#78350f")
        # Forklift slot cutouts (slanted along iso faces)
        poly(img, [(7, cy + 3), (9, cy + 4), (9, cy + 5), (7, cy + 4)], "#291205")
        poly(img, [(11, cy + 5), (13, cy + 6), (13, cy + 7), (11, cy + 6)], "#291205")
        poly(img, [(17, cy + 6), (19, cy + 5), (19, cy + 4), (17, cy + 5)], "#291205")
        poly(img, [(21, cy + 4), (23, cy + 3), (23, cy + 2), (21, cy + 3)], "#291205")
        # Top diamond planks
        poly(img, [(15, cy - 5), (26, cy), (15, cy + 5), (4, cy)], "#d97706")
        line(img, 7, cy - 2, 18, cy + 3, "#92400e", width=1)
        line(img, 10, cy - 3, 21, cy + 2, "#92400e", width=1)
        line(img, 13, cy - 4, 24, cy + 1, "#92400e", width=1)
        # Highlight bevel
        line(img, 15, cy - 5, 25, cy, "#fbbf24", width=1)
        line(img, 15, cy - 5, 5, cy, "#fde68a", width=1)

    draw_pallet_layer(19)
    draw_pallet_layer(12)
    return add_outline(img, color=(38, 18, 6, 255))


def _draw_single_cart(img: Image.Image, cx: int, cy: int) -> None:
    """Draw one 2:1 isometric supermarket shopping cart centered at ground anchor (cx, cy).
    Faces/extends along the SE (+X) axis so two interlock seamlessly.
    """
    # Ground anchor wheels (4 small casters along 3/4 diagonal footprint)
    for wx, wy in [(cx - 7, cy - 3), (cx + 1, cy + 1), (cx - 1, cy - 6), (cx + 7, cy - 2)]:
        rect(img, wx - 1, wy - 1, wx + 1, wy, "#1e293b")
        px(img, wx, wy, "#64748b")

    # Lower tubular steel undercarriage frame
    line(img, cx - 8, cy - 4, cx + 2, cy + 1, "#64748b", width=1)
    line(img, cx + 2, cy + 1, cx + 8, cy - 2, "#94a3b8", width=1)
    line(img, cx - 8, cy - 4, cx - 2, cy - 7, "#64748b", width=1)
    line(img, cx - 2, cy - 7, cx + 8, cy - 2, "#475569", width=1)

    # Vertical struts supporting wire basket
    for sx, sy in [(cx - 8, cy - 4), (cx + 1, cy + 0), (cx + 7, cy - 3)]:
        line(img, sx, sy, sx, sy - 6, "#94a3b8", width=1)

    # Wire-mesh basket vertices (3/4 iso trapezoid tilted slightly wider on top)
    bl_f = (cx - 9, cy - 9)   # bottom-left front
    br_f = (cx + 1, cy - 4)   # bottom-right front
    br_b = (cx + 8, cy - 7)   # bottom-right back
    bl_b = (cx - 2, cy - 12)  # bottom-left back

    tl_f = (cx - 10, cy - 17)  # top-left front (handle end)
    tr_f = (cx + 2, cy - 11)   # top-right front
    tr_b = (cx + 9, cy - 14)   # top-right back (nose)
    tl_b = (cx - 2, cy - 20)   # top-left back

    # Subtle translucent dark steel backing inside basket so wire mesh pops cleanly
    poly(img, [tl_b, tr_b, br_b, bl_b], "#1e293b")
    poly(img, [tl_f, tr_f, br_f, bl_f], "#334155")
    poly(img, [tr_f, tr_b, br_b, br_f], "#475569")

    # Wire grid lines inside near side (SW face)
    for t in (0.25, 0.5, 0.75):
        vx0 = round(tl_f[0] + (tr_f[0] - tl_f[0]) * t)
        vy0 = round(tl_f[1] + (tr_f[1] - tl_f[1]) * t)
        vx1 = round(bl_f[0] + (br_f[0] - bl_f[0]) * t)
        vy1 = round(bl_f[1] + (br_f[1] - bl_f[1]) * t)
        line(img, vx0, vy0, vx1, vy1, "#94a3b8", width=1)
    # Horizontal mid-wire on near side
    line(
        img,
        round((tl_f[0] + bl_f[0]) * 0.5), round((tl_f[1] + bl_f[1]) * 0.5),
        round((tr_f[0] + br_f[0]) * 0.5), round((tr_f[1] + br_f[1]) * 0.5),
        "#cbd5e1", width=1,
    )
    # Wire grid on nose (SE face)
    line(
        img,
        round((tr_f[0] + tr_b[0]) * 0.5), round((tr_f[1] + tr_b[1]) * 0.5),
        round((br_f[0] + br_b[0]) * 0.5), round((br_f[1] + br_b[1]) * 0.5),
        "#cbd5e1", width=1,
    )
    line(
        img,
        round((tr_f[0] + br_f[0]) * 0.5), round((tr_f[1] + br_f[1]) * 0.5),
        round((tr_b[0] + br_b[0]) * 0.5), round((tr_b[1] + br_b[1]) * 0.5),
        "#94a3b8", width=1,
    )

    # Outer chrome rim of basket (bright steel highlight)
    line(img, *tl_b, *tr_b, "#e2e8f0", width=1)
    line(img, *tr_b, *br_b, "#94a3b8", width=1)
    line(img, *br_b, *br_f, "#cbd5e1", width=1)
    line(img, *br_f, *bl_f, "#cbd5e1", width=1)
    line(img, *bl_f, *tl_f, "#cbd5e1", width=1)
    line(img, *tl_f, *tr_f, "#f8fafc", width=1)
    line(img, *tr_f, *tr_b, "#f8fafc", width=1)
    line(img, *tr_f, *br_f, "#e2e8f0", width=1)
    line(img, *tl_f, *tl_b, "#e2e8f0", width=1)

    # Bright RED plastic push handle bar & child-seat flap (instant supermarket cart cue!)
    line(img, tl_f[0] - 1, tl_f[1] - 2, tl_b[0] - 1, tl_b[1] - 2, "#dc2626", width=1)
    line(img, tl_f[0] - 1, tl_f[1] - 3, tl_b[0] - 1, tl_b[1] - 3, "#f87171", width=1)
    # Handle uprights
    line(img, tl_f[0], tl_f[1], tl_f[0] - 1, tl_f[1] - 2, "#cbd5e1", width=1)
    line(img, tl_b[0], tl_b[1], tl_b[0] - 1, tl_b[1] - 2, "#94a3b8", width=1)
    # Red child seat flap inside back rim
    poly(
        img,
        [
            (tl_f[0] + 2, tl_f[1] + 2),
            (tl_b[0] + 2, tl_b[1] + 2),
            (tl_b[0] + 3, tl_b[1] + 5),
            (tl_f[0] + 3, tl_f[1] + 5),
        ],
        "#ef4444",
    )
    px(img, tl_f[0] + 2, tl_f[1] + 2, "#fca5a5")


def make_def_barricade() -> Image.Image:
    """60x42 2x1 Zip-Tied Shopping Cart Barricade oriented along SE (+X) axis.
    Tile A center -> (20, 25), Tile B center -> (40, 35), midpoint -> (30, 30).
    """
    img = new_canvas(60, 42)

    # Back/NW cart (Tile A)
    _draw_single_cart(img, 20, 25)
    # Front/SE cart (Tile B) overlapped cleanly in painter's order
    _draw_single_cart(img, 40, 35)

    # Bold BRIGHT YELLOW zip-ties lashing the two carts together at the center seam!
    # Upper zip-tie loop + clasp + snip tail
    rect(img, 28, 18, 32, 20, "#facc15")
    px(img, 29, 18, "#fef08a")
    px(img, 32, 19, "#eab308")
    px(img, 33, 17, "#facc15")  # tail flick

    # Mid/front zip-tie lashing front nose to rear handle
    rect(img, 24, 23, 29, 25, "#facc15")
    px(img, 25, 23, "#fef08a")
    px(img, 28, 25, "#ca8a04")
    px(img, 23, 26, "#fde047")  # tail flick

    # Lower zip-tie linking side frames
    rect(img, 31, 26, 34, 28, "#facc15")
    px(img, 32, 26, "#fef9c3")

    return add_outline(img)


# ---------------------------------------------------------------------------
# BUILD & CONTACT SHEET
# ---------------------------------------------------------------------------

def build_all() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)

    sprites = {
        "crew_manager.png": (make_crew_manager(), (30, 30)),
        "crew_sparks.png": (make_crew_sparks(), (30, 30)),
        "crew_pip.png": (make_crew_pip(), (30, 30)),
        "enemy_stalker.png": (make_enemy_stalker(), (30, 30)),
        "enemy_skitterling.png": (make_enemy_skitterling(), (30, 30)),
        "enemy_bile_tick.png": (make_enemy_bile_tick(), (30, 30)),
        "enemy_delivery_cart.png": (make_enemy_delivery_cart(), (30, 30)),
        "def_oil_slick.png": (make_def_oil_slick(), (30, 30)),
        "def_pallets.png": (make_def_pallets(), (30, 30)),
        "def_barricade.png": (make_def_barricade(), (60, 42)),
    }

    for filename, (img, expected_size) in sprites.items():
        assert img.size == expected_size, f"{filename}: expected {expected_size}, got {img.size}"
        assert img.mode == "RGBA", f"{filename}: expected RGBA, got {img.mode}"
        out_path = OUT_DIR / filename
        img.save(out_path, "PNG")
        print(f"Wrote {out_path} ({img.width}x{img.height})")

    if not CONTACT_SHEET_ENV:
        return

    # Build 6x nearest-neighbor visual contact sheet on a dark slate board background
    contact_path = Path(CONTACT_SHEET_ENV)
    contact_path.parent.mkdir(parents=True, exist_ok=True)
    scale = 6
    bg = hex_rgba("#1e293b")
    cell_bg = hex_rgba("#0f172a")
    grid_col = hex_rgba("#334155")
    text_col = hex_rgba("#e2e8f0")

    cols = 4
    slot_w, slot_h = 30 * scale + 28, 30 * scale + 42
    # Row 0: Crew (3) + def_oil_slick
    # Row 1: Enemies (4)
    # Row 2: def_pallets + def_barricade (spans 2 slots) + flipped barricade
    sheet_w = cols * slot_w + 20
    sheet_h = 2 * slot_h + (42 * scale + 48) + 20
    sheet = Image.new("RGBA", (sheet_w, sheet_h), bg)
    draw = ImageDraw.Draw(sheet)

    def place_slot(x: int, y: int, w: int, h: int, label: str, im: Image.Image) -> None:
        draw.rectangle((x, y, x + w, y + h), fill=cell_bg, outline=grid_col, width=2)
        up = im.resize((im.width * scale, im.height * scale), Image.NEAREST)
        ix = x + (w - up.width) // 2
        iy = y + 26 + (h - 26 - up.height) // 2
        # Subtle ground reference line
        gy = iy + up.height - 2 * scale
        draw.line((ix, gy, ix + up.width, gy), fill=hex_rgba("#1e3a5f"), width=1)
        sheet.alpha_composite(up, (ix, iy))
        draw.text((x + 8, y + 6), label, fill=text_col)

    row0 = [
        ("crew_manager (30x30)", sprites["crew_manager.png"][0]),
        ("crew_sparks (30x30)", sprites["crew_sparks.png"][0]),
        ("crew_pip (30x30)", sprites["crew_pip.png"][0]),
        ("def_oil_slick (30x30)", sprites["def_oil_slick.png"][0]),
    ]
    for i, (lbl, im) in enumerate(row0):
        place_slot(10 + i * slot_w, 10, slot_w - 8, slot_h - 8, lbl, im)

    row1 = [
        ("enemy_stalker (30x30)", sprites["enemy_stalker.png"][0]),
        ("enemy_skitterling (30x30)", sprites["enemy_skitterling.png"][0]),
        ("enemy_bile_tick (30x30)", sprites["enemy_bile_tick.png"][0]),
        ("enemy_delivery_cart (30x30)", sprites["enemy_delivery_cart.png"][0]),
    ]
    for i, (lbl, im) in enumerate(row1):
        place_slot(10 + i * slot_w, 10 + slot_h, slot_w - 8, slot_h - 8, lbl, im)

    y2 = 10 + 2 * slot_h
    h2 = 42 * scale + 38
    bar = sprites["def_barricade.png"][0]
    bar_sw = bar.transpose(Image.FLIP_LEFT_RIGHT)
    w_pal = 210
    w_bar = (sheet_w - 20 - w_pal - 16) // 2
    # Wait: scale barricade down only if needed so it fits cleanly inside slot
    if w_bar < bar.width * scale + 16:
        sheet_w = w_pal + 2 * (bar.width * scale + 28) + 36
        old_sheet = sheet
        sheet = Image.new("RGBA", (sheet_w, sheet_h), bg)
        sheet.paste(old_sheet, (0, 0))
        draw = ImageDraw.Draw(sheet)
        w_bar = (sheet_w - 20 - w_pal - 16) // 2
    place_slot(10, y2, w_pal, h2, "def_pallets (30x30)", sprites["def_pallets.png"][0])
    place_slot(10 + w_pal + 8, y2, w_bar, h2, "def_barricade SE (60x42)", bar)
    place_slot(10 + w_pal + 8 + w_bar + 8, y2, w_bar, h2, "def_barricade SW flipped", bar_sw)

    sheet.save(contact_path, "PNG")
    print(f"Wrote contact sheet: {contact_path} ({sheet.width}x{sheet.height})")


if __name__ == "__main__":
    build_all()

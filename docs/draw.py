"""Draws the pictures of the README: python3 docs/draw.py. Each one has a day and a night version.

Everything is plain SVG, so it stays sharp and small, and moves without a video. All movement shares one clock of 14 seconds,
which is why `python3 docs/draw.py 6.5 FOLDER` can write the pictures as they look after 6.5 seconds.
"""
import math
import random
import sys
from pathlib import Path

LOOP = 14
MONO = "ui-monospace, SFMono-Regular, Menlo, Consolas, 'Liberation Mono', monospace"
SANS = "-apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif"
AT = float(sys.argv[1]) if len(sys.argv) > 1 else None


def n(value):
    return f"{value:.1f}".removesuffix(".0")


def tag(name, inside="", **attributes):
    text = "".join(f' {key.rstrip("_").replace("_", "-")}="{n(value) if isinstance(value, float) and abs(value) >= 2 else value}"' for key, value in attributes.items() if value is not None)
    return f"<{name}{text}>{inside}</{name}>" if inside else f"<{name}{text}/>"


def group(*parts, **attributes):
    return tag("g", "".join(parts), **attributes)


def put(x, y, *parts, turn=0, size=1, class_=None, style=None):
    """Parts at a place. The class sits on a group of its own, so that a movement starts from that place."""
    inside = "".join(parts)
    where = f"translate({n(x)} {n(y)})" + (f" rotate({n(turn)})" if turn else "") + (f" scale({size})" if size != 1 else "")
    return group(group(inside, class_=class_, style=style) if class_ else inside, transform=where)


def line(d, colour, width, **more):
    return tag("path", d=d, fill="none", stroke=colour, stroke_width=width, stroke_linecap=more.pop("cap", "round"), stroke_linejoin="round", **more)


def text(words, x, y, size, colour, weight=600, width=None, **more):
    return tag("text", words, x=n(x), y=n(y), font_size=size, font_weight=weight, fill=colour, textLength=n(width) if width else None, lengthAdjust="spacingAndGlyphs" if width else None, **more)


def fade(name, *stops, kind="linearGradient", **where):
    return tag(kind, "".join(tag("stop", offset=at, stop_color=colour, stop_opacity=o if o != 1 else None) for at, colour, o in stops), id=name, **where)


def act(name, frames, ease="linear", delay=""):
    """A movement on the shared clock. Frames: percent of the loop, or several with commas, to CSS."""
    start = f"calc(var(--t,0s) + {delay})" if delay else "var(--t,0s)"
    return f".{name}{{animation:{name} {LOOP}s {start} {ease} infinite}}@keyframes {name}{{" + "".join(",".join(f"{p}%" for p in str(at).split(",")) + f"{{{css}}}" for at, css in frames.items()) + "}\n"


def show(name, start, end, move="translateY(8px)", ease="linear"):
    """Appears at `start` percent and goes away at `end`."""
    return act(name, {f"0,{start}": f"opacity:0;transform:{move}", f"{start + 4},{end}": "opacity:1;transform:none", f"{end + 3},100": "opacity:0;transform:none"}, ease)


# The title: centre lines on a height of 98 for small letters.
LETTERS = {
    "B": (92, "M4-146V0H52C76 0 92-16 92-38C92-62 76-76 50-76H4M50-76C72-76 84-92 84-110C84-132 70-146 48-146H4"),
    "E": (82, "M82-146H4V0H82M4-76H72"),
    "T": (100, "M0-146H100M50-146V0"),
    "c": (84, "M84-76C76-90 62-98 46-98C20-98 0-78 0-49C0-20 20 0 46 0C62 0 76-8 84-22"),
    "d": (92, "M92-49C92-78 72-98 46-98C20-98 0-78 0-49C0-20 20 0 46 0C72 0 92-20 92-49M92-154V0"),
    "e": (90, "M3-51H90C90-80 70-98 46-98C20-98 0-78 0-49C0-18 20 0 48 0C66 0 80-8 88-23"),
    "h": (86, "M4-154V0M4-52C4-82 22-98 46-98C72-98 86-82 86-54V0"),
    "i": (8, "M4-98V0M4-137v.1"),
    "k": (74, "M4-154V0M68-98L6-40M28-60L74 0"),
    "n": (86, "M4-98V0M4-52C4-82 22-98 46-98C72-98 86-82 86-54V0"),
    "o": (92, "M46-98C72-98 92-78 92-49C92-20 72 0 46 0C20 0 0-20 0-49C0-78 20-98 46-98Z"),
    "r": (46, "M4-98V0M4-56C6-84 22-98 46-97"),
    "t": (54, "M24-138V-32C24-8 36 0 54-1M0-98H52"),
    "u": (86, "M4-98V-44C4-16 20 0 43 0C68 0 82-18 82-46M82-98V0"),
    "w": (124, "M0-98L30 0L62-92L94 0L124-98"),
}
WRITE = ".pen path{stroke-dasharray:1.02 1.02;" + ("" if AT is not None else "animation:write .55s calc(.25s + var(--n)*.2s) ease-in-out backwards") + "}@keyframes write{from{stroke-dashoffset:1.03;opacity:0}5%{opacity:1}to{stroke-dashoffset:0}}\n"


def title(word, x, y, scale, layers, gap=38, pen=36):
    """The word in layers of (dx, dy, width, colour, more). It appears as if somebody wrote it."""
    at, plain, pens = 0, "", ""
    for i, letter in enumerate(word):
        width, path = LETTERS[letter]
        plain += f'<path d="{path}" transform="translate({at} 0)"/>'
        pens += f'<path d="{path}" pathLength="1" transform="translate({at} 0)" style="--n:{i}"/>'
        at += width + gap
    ink = "".join(tag("use", href="#word", transform=f"translate({dx} {dy})", stroke=colour, stroke_width=width, **more) for dx, dy, width, colour, more in layers)
    mask = tag("mask", group(pens, class_="pen", stroke="#fff", stroke_width=pen, fill="none", stroke_linecap="round", stroke_linejoin="round"), id="pen", maskUnits="userSpaceOnUse", x=-90, y=-250, width=at + 150, height=350)
    return tag("defs", group(plain, id="word") + mask) + group(group(ink, mask="url(#pen)"), transform=f"translate({x} {y}) scale({scale})", fill="none", stroke_linecap="round", stroke_linejoin="round")


def stamp(words, width, colour="#d9482b", ink="#fff"):
    return tag("rect", x=n(-width / 2 - 22), y=-20, width=width + 44, height=40, rx=20, fill=colour) + text(words, -width / 2, 7, 20, ink, 700, width)


def note(words, c, dot=None, size=17):
    """A small card with a line of text, from its left end."""
    long, edge = len(words) * size * .6, 33 if dot else 17
    out = tag("rect", x=2.5, y=4, width=n(long + edge + 15), height=36, rx=18, fill=c["shadow"], opacity=round(c["shade"] * .7, 2)) + tag("rect", width=n(long + edge + 15), height=36, rx=18, fill=c["card"])
    return group(out, tag("circle", cx=19, cy=18, r=5.5, fill=dot) if dot else "", text(words, edge, 24, size, c["cardink"], 600, long), font_family=MONO)


def cursor(size=1.0):
    d = "M0 0V25L6.4 19.2L10.8 29L15.4 27L11.1 17.4H19.4Z"
    return group(tag("path", d=d, fill="#000", opacity=.28, transform="translate(2.5 3.5)"), tag("path", d=d, fill="#111", stroke="#fff", stroke_width=2, stroke_linejoin="round"), transform=f"scale({size})")


STILL = "@media (prefers-reduced-motion:reduce){*{animation-play-state:paused!important;animation-delay:-9s!important}}"


def svg(width, height, about, moves, defs, *parts):
    clock = f"svg{{--t:-{AT}s}} *{{animation-play-state:paused!important}}" if AT is not None else STILL
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {width} {height}" role="img" font-family="{SANS}"><title>{about}</title><style>{moves}{clock}</style><defs>{defs}'
            f'<clipPath id="frame"><rect width="{width}" height="{height}" rx="22"/></clipPath></defs>' + group(*parts, clip_path="url(#frame)") + "</svg>\n")


def main(pictures, day, night, start):
    """`start`: scenes that begin with an empty stage, and the second at which something is already going on."""
    out = Path(sys.argv[2]) if len(sys.argv) > 2 else Path(__file__).parent
    for draw in pictures:
        for end, colours in {"": day, "-night": night}.items():
            begin = f"<style>svg{{--t:-{start.get(draw.__name__, 0) if AT is None else 0}s}}"
            (out / f"{draw.__name__}{end}.svg").write_text(draw(colours).replace("<style>", begin, 1))


DAY = dict(cloth="#4f79c4", cloth2="#2f55a0", light="#a9c5f2", dark="#1c3872", inside="#152a58", thread="#f59a3c", thread2="#c96a17", shine="#ffd08a", shadow="#0c1d45", shade=.42, ink="#ffffff",
           card="#ffffff", cardink="#1b2440", cardsoft="#7b86a3", rim="#ffdf9a", rim2="#c8943b", pale="#dfe9fb", wash=.30)
NIGHT = dict(cloth="#28324f", cloth2="#141a30", light="#6476a8", dark="#090d1b", inside="#04060d", thread="#ffab4d", thread2="#b96418", shine="#ffe0ac", shadow="#000000", shade=.6, ink="#eef3ff",
             card="#1d2540", cardink="#eef3ff", cardsoft="#96a3c7", rim="#ffdf9a", rim2="#a97a2c", pale="#c3cfec", wash=.10)
RED, GREEN, VIOLET, SKY, PINK, SAND, MINT, GRAPE = "#e4573d", "#2fa36b", "#7d5bd0", "#2f9bd8", "#e2679b", "#e0a02c", "#1f9c98", "#5b4bb8"
ICONS = {  # filled shapes, then lines
    "wifi": ("", "M-12-3A17 17 0 0 1 12-3M-7 3A10 10 0 0 1 7 3M0 9v.1"),
    "cloud": ("M-8 8H8A6 6 0 0 0 9-4A9 9 0 0 0-8-5A6.6 6.6 0 0 0-8 8Z", ""),
    "moon": ("M3-12A12 12 0 1 0 12 5A10 10 0 0 1 3-12Z", ""),
    "bell": ("M-10 6C-6 2-8-1-7-5C-5-12 5-12 7-5C8-1 6 2 10 6ZM-3 9A3 3 0 0 0 3 9Z", ""),
    "music": ("M-9 9a4.5 3.6 0 1 0 9 0a4.5 3.6 0 1 0-9 0ZM3 6a4.5 3.6 0 1 0 9 0a4.5 3.6 0 1 0-9 0Z", "M-1 9V-8L11-11V6"),
    "bolt": ("M3-13L-9 3H-1L-3 13L9-3H1Z", ""),
    "cup": ("M-10-5H6V3A6 6 0 0 1 0 9H-4A6 6 0 0 1-10 3Z", "M6-3H8A3.5 3.5 0 0 1 8 4H6M-5-9v-3M1-9v-3"),
    "lock": ("M-8-2H8V10H-8Z", "M-5-2V-6A5 5 0 0 1 5-6V-2"),
    "eye": ("M-3.6 0a3.6 3.6 0 1 0 7.2 0a3.6 3.6 0 1 0-7.2 0Z", "M-13 0C-7-9 7-9 13 0C7 9-7 9-13 0Z"),
    "drop": ("M0-13C6-5 9-1 9 4A9 9 0 0 1-9 4C-9-1-6-5 0-13Z", ""),
    "star": ("M0-12L3.6-4.4L12-3.4L5.8 2.4L7.4 10.8L0 6.6L-7.4 10.8L-5.8 2.4L-12-3.4L-3.6-4.4Z", ""),
    "calendar": ("", ""),
}
PINS = [("cup", SAND), ("moon", GRAPE), ("bolt", RED), ("cloud", SKY), ("music", PINK), ("lock", GREEN), ("star", VIOLET), ("drop", MINT), ("bell", RED), ("eye", GRAPE), ("calendar", "#fff"), ("wifi", GREEN)]


def pin(kind, colour, c, r=18):
    """An enamel pin: a gold rim, a colour and a white sign."""
    s = r / 18
    square = kind in ("calendar", "lock", "bell", "music", "bolt")
    shape = lambda k, **more: tag("rect", x=n(-k), y=n(-k), width=n(2 * k), height=n(2 * k), rx=n(k * .42), **more) if square else tag("circle", r=n(k), **more)
    solid, lines = ICONS[kind]
    sign = tag("path", d=solid, fill="#fff") if solid else ""
    sign += line(lines, "#fff", 2.7) if lines else ""
    if kind == "calendar":
        sign = tag("path", d="M-18-4V-10.5A7.5 7.5 0 0 1-10.5-18H10.5A7.5 7.5 0 0 1 18-10.5V-4Z", fill=RED) + text("29", -9.5, 12, 16, "#2b2f3d", 800, 19)
        return put(3, 5, shape(r, fill=c["shadow"], opacity=c["shade"])) + shape(r + 1.6 * s, fill=c["rim2"]) + shape(r + .4 * s, fill=c["rim"]) + group(tag("rect", x=-16.5, y=-16.5, width=33, height=33, rx=6.6, fill="#fff") + group(sign, transform="scale(.917)"), transform=f"scale({s:.2f})")
    shine = line("M-10-7.5A13 13 0 0 1-3-12.4", "#fff", 2.6, opacity=.6)
    return put(3, 5, shape(r, fill=c["shadow"], opacity=c["shade"])) + shape(r + 1.6 * s, fill=c["rim2"]) + shape(r + .4 * s, fill=c["rim"]) + shape(r - 1.6 * s, fill=colour) + group(group(sign, transform="scale(.86)"), shine, transform=f"scale({s:.2f})")


def app(c, r=20):
    """Tuck's own icon: three lines that get shorter."""
    s = r / 20
    return put(3, 5, tag("rect", x=-r, y=-r, width=2 * r, height=2 * r, rx=n(r * .45), fill=c["shadow"], opacity=c["shade"])) + tag("rect", x=-r, y=-r, width=2 * r, height=2 * r, rx=n(r * .45), fill="url(#app)", stroke="#fff", stroke_width=n(2 * s)) + group(line("M-10-7H10M-10 0H5M-10 7H0", "#fff", 4.2), transform=f"scale({s:.2f})")


def stitches(d, c, width=4.0, long=13, gap=7, class_=None):
    """Orange thread: every stitch has a shadow and a light side."""
    dash = f"{long} {gap}"
    return group(line(d, c["shadow"], width, stroke_dasharray=dash, opacity=.45, transform="translate(1.4 2.4)"), line(d, c["thread2"], width, stroke_dasharray=dash), line(d, c["thread"], width * .74, stroke_dasharray=dash, transform="translate(-.3 -.6)"),
                 line(d, c["shine"], width * .24, stroke_dasharray=f"{long * .6:.1f} {gap + long * .4:.1f}", stroke_dashoffset=n(-long * .2), transform="translate(-.6 -1.2)"), class_=class_)


def denim(c, width, height, seed=1):
    rnd = random.Random(seed)
    slubs = lambda count: "".join(f"M{rnd.randrange(width)} {rnd.randrange(-40, height)}v{rnd.randrange(14, 130)}" for _ in range(count))
    return (tag("rect", width=width, height=height, fill="url(#cloth)") + tag("rect", width=width, height=height, fill="url(#twill)")
            + line(slubs(width * height // 5200), c["light"], 1.5, opacity=.2) + line(slubs(width * height // 6500), c["dark"], 1.7, opacity=.24) + tag("rect", width=width, height=height, fill="url(#wash)"))


def cloth(c, d, more=""):
    """A second piece of the same cloth on top, with its shadow."""
    return tag("path", d=d, fill=c["shadow"], opacity=round(c["shade"] * .85, 2), transform="translate(7 11)") + tag("path", d=d, fill="url(#cloth)") + tag("path", d=d, fill="url(#twill)") + tag("path", d=d, fill=c["light"], opacity=.13) + line(d, c["dark"], 2, opacity=.5) + more


def rivet(x, y, c):
    return put(x, y, tag("circle", r=9, fill=c["shadow"], opacity=c["shade"], transform="translate(2 3)") + tag("circle", r=9, fill="#8c4b22") + tag("circle", r=7.4, fill="#d98a4e") + tag("circle", r=3.6, fill="#a85f2e") + line("M-4.6-2.6A5.4 5.4 0 0 1-1-5.2", "#ffdcb8", 1.8))


def pocket(c, w=380, h=350, bulge="bulge"):
    """Two parts, so that something can stand in between: the dark inside, and the front with the three lines of the app icon sewn on."""
    a = w / 2
    back = tag("path", d=f"M{-a + 6} 4C{-a * .5}-26 {a * .5}-26 {a - 6} 4V40H{-a + 6}Z", fill=c["inside"]) + line(f"M{-a + 6} 4C{-a * .5}-26 {a * .5}-26 {a - 6} 4", c["light"], 3, opacity=.35)
    shape = f"M{-a} 0C{-a * .5} 16 {a * .5} 16 {a} 0L{a - 6} {h * .74:.0f}L0 {h}L{-a + 6} {h * .74:.0f}Z"
    inner = lambda k: f"M{-a + k} {k * .3 + 4:.0f}L{-a + 6 + k * .9:.0f} {h * .74 - k * .55:.0f}L0 {h - k * 1.12:.0f}L{a - 6 - k * .9:.0f} {h * .74 - k * .55:.0f}L{a - k} {k * .3 + 4:.0f}"
    hem = lambda k: f"M{-a + 4} {k}C{-a * .5} {k + 16} {a * .5} {k + 16} {a - 4} {k}"
    s = w / 380
    mark = "".join(stitches(f"M{-78 * s:.0f} {y * s:.0f}H{(x) * s:.0f}", c, 13 * s, 5 * s, 1.6 * s) for y, x in ((118, 78), (164, 28), (210, -22)))
    front = cloth(c, shape) + stitches(inner(12), c, 3.8) + stitches(inner(24), c, 3.8) + stitches(hem(38 * s), c, 3.8) + mark + rivet(-a + 15, 18, c) + rivet(a - 15, 18, c)
    return back, group(front, class_=bulge)


def band(c, width, height, loops=()):
    out = tag("rect", x=-20, y=6, width=width + 40, height=height, fill=c["shadow"], opacity=c["shade"] * .7) + tag("rect", x=-20, y=-20, width=width + 40, height=height + 20, fill="url(#cloth)") + tag("rect", x=-20, y=-20, width=width + 40, height=height + 20, fill="url(#twill)")
    out += tag("rect", x=-20, y=-20, width=width + 40, height=height + 20, fill=c["light"], opacity=.16) + line(f"M-20 {height}H{width + 20}", c["dark"], 2.5, opacity=.6)
    out += stitches(f"M-20 {height - 11}H{width + 20}", c) + stitches(f"M-13 11H{width + 20}", c)
    for x in loops:
        out += cloth(c, f"M{x - 15}-14H{x + 15}V{height + 10}H{x - 15}Z") + stitches(f"M{x - 8}-14V{height + 6}", c, 3) + stitches(f"M{x + 8}-14V{height + 6}", c, 3)
    return out


def menu(c, rows, picked=None, w=232):
    """The list that opens under Tuck's icon."""
    h = 16 + 36 * len(rows)
    out = tag("rect", x=5, y=8, width=w, height=h, rx=13, fill=c["shadow"], opacity=c["shade"]) + tag("rect", width=w, height=h, rx=13, fill=c["card"])
    for i, (kind, colour, name) in enumerate(rows):
        y = 26 + 36 * i
        row = lambda ink: put(27, y, pin(kind, colour, c, 11)) + text(name, 48, y + 6, 17, ink, 550)
        out += row(c["cardink"]) + (group(tag("rect", x=7, y=y - 17, width=w - 14, height=34, rx=8, fill="#2f6bea"), row("#fff"), class_="picked") if i == picked else "")
    return out


def needle(turn=0):
    return group(tag("path", d="M0-3.4C40-4 90-2.6 128 0C90 2.6 40 4 0 3.4C-7 3-7-3 0-3.4Z", fill="#000", opacity=.3, transform="translate(4 7)"), tag("path", d="M0-3.4C40-4 90-2.6 128 0C90 2.6 40 4 0 3.4C-7 3-7-3 0-3.4Z", fill="#dfe5ee"),
                 tag("path", d="M0 .5C40 1 90 .8 128 0C90 2.6 40 4 0 3.4C-4 3-5 1 0 .5Z", fill="#98a3b5"), line("M2 0H15", "#5b6679", 2.4), transform=f"rotate({turn})")


def tuck(c, width, height, about, moves, *parts, seed=1):
    defs = fade("cloth", (0, c["cloth"], 1), (1, c["cloth2"], 1), x1=0, y1=0, x2=.5, y2=1) + fade("app", (0, "#5480ff", 1), (1, "#2938b3", 1), x1=0, y1=0, x2=0, y2=1)
    defs += fade("wash", (0, "#fff", c["wash"]), (.6, "#fff", 0), (1, c["dark"], .34), kind="radialGradient", cx=.4, cy=.45, r=.8)
    defs += tag("pattern", line("M0-1V9", c["light"], 1.5, cap="butt", opacity=.3) + line("M3.1-1V9", c["dark"], 1.3, cap="butt", opacity=.26) + line("M0 1.5H5.4M0 5.2H5.4", c["dark"], .9, cap="butt", opacity=.2), id="twill", width=5.4, height=7.4, patternUnits="userSpaceOnUse", patternTransform="rotate(38)")
    return svg(width, height, about, moves, defs, denim(c, width, height, seed), *parts)


# A pin jumps from the bar into the pocket, and later back: sideways at an even speed, up and down as if thrown.
def jumps(go, back, up=-46, step=.2):
    x = {f"0,{go}": "transform:none", f"{go + 7},{back}": "transform:translateX(var(--x))", f"{back + 7},100": "transform:none"}
    rise, fall = "animation-timing-function:cubic-bezier(.2,.6,.5,1)", "animation-timing-function:cubic-bezier(.5,0,.9,.6)"
    y = {f"0,{go}": f"transform:none;{rise}", go + 2.4: f"transform:translateY({up}px) rotate(calc(var(--r)*.4)) scale(1.3);{fall}", f"{go + 7},{back}": f"transform:translateY(var(--d)) rotate(var(--r));animation-timing-function:cubic-bezier(.1,.5,.5,1)",
         back + 4.6: f"transform:translateY({up}px) rotate(calc(var(--r)*.2));animation-timing-function:ease-in", f"{back + 6.4},100": "transform:none"}
    return act("jx", x, delay=f"var(--n)*{step}s") + act("jy", y, delay=f"var(--n)*{step}s")


def jumper(i, x, y, to, down, c, r=19, turn=None):
    kind, colour = PINS[i % len(PINS)]
    turn = turn if turn is not None else (-1) ** i * (140 + 23 * (i % 4))
    return put(x, y, group(group(pin(kind, colour, c, r), class_="jy"), class_="jx", style=f"--n:{i};--x:{n(to - x)}px;--d:{down}px;--r:{turn}deg"))


def hero(c):
    moves = WRITE + jumps(7, 77) + act("bulge", {0: "transform:none", **{p: f"transform:{'scale(1.014,.992) translateY(3px)' if k % 2 else 'none'}" for k, p in enumerate(range(12, 39, 2))}, "100": "transform:none"})
    moves += act("list", {"0,46": "transform:translateY(215px);animation-timing-function:cubic-bezier(.2,1.25,.4,1)", "51,69": "transform:none;animation-timing-function:ease-in", "74,100": "transform:translateY(215px)"})
    moves += act("mouse", {"0,33": "opacity:0;transform:translate(130px,240px);animation-timing-function:cubic-bezier(.3,0,.2,1)", 36: "opacity:1", "41,51": "opacity:1;transform:none;animation-timing-function:cubic-bezier(.3,0,.2,1)", "58,68": "opacity:1;transform:translate(-80px,170px)", "74,100": "opacity:0;transform:translate(60px,300px)"})
    moves += act("press", {"0,43": "transform:none", 44.2: "transform:scale(.84)", "46,100": "transform:none"}) + act("picked", {"0,57": "opacity:0", "57.6,100": "opacity:1"}) + act("tail", {"0,50,100": "transform:rotate(-1.5deg)", "25,75": "transform:rotate(1.5deg)"}, "ease-in-out")
    back, front = pocket(c)
    pins = "".join(jumper(i, 532 + 44 * i, 46, *{2: (812, 286), 6: (1104, 288), 9: (1066, 292)}.get(i, (850 + 37 * (i * 5 % 7), 372)), c) for i in range(12))
    satin = [(5, 8, 30, c["shadow"], dict(opacity=c["shade"])), (0, 0, 30, c["thread2"], {}), (0, 0, 27, c["thread"], {}), (0, 0, 27, c["thread2"], dict(stroke_dasharray="1.5 4.6", stroke_linecap="butt", opacity=.62)), (-3.4, -4.4, 9, c["shine"], dict(stroke_dasharray="4.2 1.9", stroke_linecap="butt", opacity=.6))]
    list_ = menu(c, [("calendar", "#fff", "Calendar"), ("cloud", SKY, "Cloud"), ("music", PINK, "Music"), ("bell", RED, "Reminders"), ("lock", GREEN, "Passwords")], 0)
    end = "M563 352C600 372 640 330 622 296C606 268 570 292 596 322C620 350 668 346 694 322"
    parts = [
        stitches("M-10 612C240 584 470 640 700 604S1100 560 1300 600", c, 4.2) + stitches("M-10 628C240 600 470 656 700 620S1100 576 1300 616", c, 4.2),
        band(c, 1280, 92, (330,)),
        title("Tuck", 84, 352, 1.12, satin, 40, 40),
        group(line(end, c["shadow"], 4.5, opacity=.35, transform="translate(3 5)"), line(end, c["thread2"], 4.5), line(end, c["thread"], 3, transform="translate(-.4 -.7)")),
        put(690, 325, group(needle(-38), class_="tail")),
        text("One icon for a crowded", 84, 440, 36, c["ink"], 650, letter_spacing=-.4), text("Mac menu bar.", 84, 485, 36, c["ink"], 650, letter_spacing=-.4),
        put(960, 332, back), pins, put(844, 176, group(list_, class_="list")), put(960, 332, front),
        put(1078, 46, group(app(c, 21), class_="press")), text("Tue 9:41", 1122, 53, 20, c["ink"], 650, 92),
        put(1084, 52, cursor(1.25), class_="mouse"),
    ]
    return tuck(c, 1280, 720, "Blue jeans. The icons of a crowded menu bar are pins on the waistband. One after the other they jump into the pocket, until only Tuck's own icon is left. A click on it, and a list of them comes out of the pocket.", moves, *parts)


def pick(c):
    """Click, pick a line, and that icon comes back to the bar and opens."""
    moves = act("list", {"0,8": "transform:translateY(200px);animation-timing-function:cubic-bezier(.2,1.2,.4,1)", "13,38": "transform:none;animation-timing-function:ease-in", "43,100": "transform:translateY(200px)"})
    moves += act("mouse", {"0,3": "transform:translate(-226px,112px);animation-timing-function:cubic-bezier(.3,0,.2,1)", "6,12": "transform:none;animation-timing-function:cubic-bezier(.3,0,.2,1)", "20,40": "transform:translate(-306px,118px);animation-timing-function:cubic-bezier(.3,0,.2,1)", "52,100": "transform:translate(-226px,112px)"})
    moves += act("press", {"0,7": "transform:none", 8: "transform:scale(.82)", "9.4,100": "transform:none"}) + act("picked", {"0,18.5": "opacity:0", "19,100": "opacity:1"})
    moves += act("cx", {"0,36": "transform:translateX(-296px)", "46,88": "transform:none", "95,100": "transform:translateX(-296px)"})
    moves += act("cy", {"0,36": "transform:translateY(215px) rotate(-200deg);animation-timing-function:cubic-bezier(.1,.6,.4,1)", 42.5: "transform:translateY(-16px) rotate(-40deg);animation-timing-function:ease-in", "46,88": "transform:none;animation-timing-function:ease-in", "95,100": "transform:translateY(215px) rotate(-200deg)"})
    moves += show("panel", 47, 84, "translateY(-12px) scale(.96)", "cubic-bezier(.2,1.2,.4,1)")
    back, front = pocket(c, 270, 250, None)
    days = "".join(text(str(d), 18 + 29 * (d % 7) - (3 if d < 10 else 7), 78 + 23 * (d // 7), 13, "#fff" if d == 29 else c["cardink"], 700 if d == 29 else 550) for d in range(1, 32))
    panel = tag("rect", x=4, y=7, width=210, height=184, rx=13, fill=c["shadow"], opacity=c["shade"]) + tag("rect", width=210, height=184, rx=13, fill=c["card"]) + text("December", 14, 28, 17, RED, 750) + "".join(text(d, 18 + 29 * i - 5, 52, 12, c["cardsoft"], 650) for i, d in enumerate("MTWTFSS")) + tag("circle", cx=18 + 29, cy=73 + 23 * 4, r=11.5, fill=RED) + days
    return tuck(c, 620, 340, "A click on Tuck's icon, and the list comes out of the pocket. Calendar is picked: its pin jumps back to the bar and opens its month.", moves,
        band(c, 620, 64), put(178, 218, back), put(456, 32, group(group(pin("calendar", "#fff", c, 19), class_="cy"), class_="cx")), put(66, 92, group(menu(c, [("cup", SAND, "Awake"), ("calendar", "#fff", "Calendar"), ("cloud", SKY, "Cloud"), ("music", PINK, "Music")], 1), class_="list")), put(178, 218, front),
        put(352, 78, panel, class_="panel"), put(508, 32, group(app(c, 19), class_="press")), text("9:41", 542, 39, 19, c["ink"], 650, 46), put(512, 38, cursor(1.1), class_="mouse"), seed=5)


def choose(c):
    """Tick an icon, and it is tucked."""
    row, ticked = [(82, 0), (196, 3), (310, 4), (424, 8), (538, 11)], {1: 16, 3: 38}
    moves = act("mouse", {"0,6": "transform:translate(130px,60px);animation-timing-function:cubic-bezier(.3,0,.2,1)", "14,28": "transform:none;animation-timing-function:cubic-bezier(.3,0,.2,1)", "36,50": "transform:translate(228px,0);animation-timing-function:cubic-bezier(.3,0,.2,1)", "62,100": "transform:translate(130px,60px)"})
    parts = back = ""
    for i, (x, kind) in enumerate(row):
        box = f"M{x - 17} 166H{x + 17}V200H{x - 17}Z"
        parts += tag("path", d=box, fill=c["dark"], opacity=.28) + stitches(box, c, 3.4, 8, 4.4)
        name, colour = PINS[kind]
        if i in ticked:
            t = ticked[i]
            moves += act(f"tick{i}", {f"0,{t}": "stroke-dashoffset:1.03;opacity:0", t + .3: "opacity:1", f"{t + 4},88": "stroke-dashoffset:0;opacity:1", "90,100": "stroke-dashoffset:0;opacity:0"})
            moves += act(f"in{i}", {f"0,{t + 6}": "transform:none;animation-timing-function:cubic-bezier(.2,.6,.5,1)", t + 8.5: "transform:translate(26px,-34px) rotate(40deg) scale(1.12);animation-timing-function:cubic-bezier(.5,0,.9,.6)", f"{t + 14},84": "transform:translate(56px,230px) rotate(170deg);animation-timing-function:cubic-bezier(.1,.5,.5,1)", 89: "transform:translate(20px,-26px) rotate(30deg);animation-timing-function:ease-in", "92,100": "transform:none"})
            tick = lambda colour, width, **more: line(f"M{x - 10} 183L{x - 2} 191L{x + 15} 168", colour, width, pathLength=1, class_=f"tick{i}", stroke_dasharray="1.02 1.02", **more)
            parts += tick(c["shadow"], 8, transform="translate(2 3)") + tick(c["thread2"], 8) + tick(c["thread"], 5.5)
        back += put(x, 92, pin(name, colour, c, 32), class_=f"in{i}" if i in ticked else None)
    hem = "M-20 262C150 276 470 276 640 262V400H-20Z"
    front = cloth(c, hem) + stitches("M-20 276C150 290 470 290 640 276", c, 3.8) + stitches("M-20 312C150 326 470 326 640 312", c, 3.8)
    inside = tag("path", d="M-20 262C150 244 470 244 640 262V300H-20Z", fill=c["inside"])
    return tuck(c, 620, 340, "Five pins with a box under each. Two boxes are ticked, and those two pins jump into the pocket.", moves, parts, inside, back, front, put(202, 188, cursor(1.25), class_="mouse"), seed=9)


def tape(c):
    """The trick: a divider that is far too wide."""
    slide = {"0,14": "transform:none;animation-timing-function:cubic-bezier(.5,0,.3,1)", "34,72": "transform:translateX(-470px);animation-timing-function:cubic-bezier(.6,0,.3,1)", "84,100": "transform:none"}
    moves = act("push", slide) + show("wide", 34, 68)
    ticks = "".join(f"M{x} 0v{18 if k % 5 == 0 else 10}" for k, x in enumerate(range(12, 1000, 13)))
    strip = tag("rect", x=0, y=3, width=1000, height=46, fill=c["shadow"], opacity=c["shade"]) + tag("rect", width=1000, height=46, fill="#ffd23f") + tag("rect", y=38, width=1000, height=8, fill="#e8b01c") + line(ticks, "#3a2c05", 2, cap="butt") + "".join(text(f"{k * 500:,}", 12 + 65 * k + 5, 34, 14, "#3a2c05", 700) for k in range(1, 15)) + tag("rect", x=-5, y=-3, width=9, height=56, rx=2, fill="#cfd6e0", stroke="#8791a3", stroke_width=1.5)
    case = tag("rect", x=-50, y=-54, width=100, height=108, rx=24, fill=c["shadow"], opacity=c["shade"], transform="translate(6 9)") + tag("rect", x=-50, y=-54, width=100, height=108, rx=24, fill=RED) + tag("rect", x=-50, y=-54, width=100, height=50, rx=24, fill="#fff", opacity=.13) + tag("circle", r=33, fill="#b83a24") + tag("circle", r=29, fill="#fff") + group(line("M-10-7H10M-10 0H5M-10 7H0", "#2f49c9", 4.6), transform="scale(1.15)")
    pins = "".join(put(38 + 50 * k, 151, pin(*PINS[i], c, 20)) for k, i in enumerate((1, 2, 3, 4, 8, 9, 10, 11)))
    bar = group(band(c, 620, 92), transform="translate(0 105)") + line("M-20 104H640", c["dark"], 2.5, opacity=.6)
    return tuck(c, 620, 340, "A tape measure stands between the pins and the clock. It rolls out, ten thousand points wide, and pushes every pin out of the picture.", moves, bar, tag("clipPath", tag("rect", width=480, height=340), id="left"), group(group(pins, group(strip, transform="translate(434 128)"), class_="push"), clip_path="url(#left)"),
        put(478, 151, case), put(566, 151, app(c, 20)), put(310, 262, stamp("10,000 points wide", 180, "#2f49c9"), class_="wide"), seed=13)


def small(c):
    """About 200 lines, sewn in one go. Then nothing moves."""
    rows = [(0, 150), (22, 210), (22, 120), (44, 232), (44, 170), (22, 60), (0, 96), (0, 30)]
    moves, seams, stops = "", "", {}
    for i, (x, w) in enumerate(rows):
        a, b, y = 5 + i * 5, 9.4 + i * 5, 66 + i * 28
        moves += act(f"sew{i}", {f"0,{a}": "stroke-dashoffset:1.03", f"{b},94": "stroke-dashoffset:0", "94.1,100": "stroke-dashoffset:1.03"})
        d = f"M{54 + x} {y}H{54 + x + w}"
        seams += tag("mask", line(d, "#fff", 24, pathLength=1, stroke_dasharray="1.02 1.02", class_=f"sew{i}"), id=f"m{i}", maskUnits="userSpaceOnUse", x=0, y=y - 20, width=620, height=40) + group(stitches(d, dict(c, thread=c["pale"], thread2="#8fa3cf", shine="#ffffff") if i in (1, 3, 4) else c, 9, 15, 5), mask=f"url(#m{i})")
        stops |= {a: f"transform:translate({54 + x}px,{y}px)", b: f"transform:translate({54 + x + w}px,{y}px)"}
    stops = {"0": f"transform:translate(54px,66px)", **stops, "52,94": "transform:translate(232px,292px) rotate(20deg)", "100": "transform:translate(54px,66px)"}
    moves += act("needle", stops, "ease-in-out") + show("rest", 54, 90)
    wound = "".join(f"M{x} {y}l108 5" for x, y in ((-54, k) for k in range(-48, 48, 7)))
    body = "M-54-52H54V52H-54Z"
    spool = tag("path", d="M-66-72H66V72H-66Z", fill=c["shadow"], opacity=c["shade"], transform="translate(8 12)") + tag("path", d=body, fill=c["thread"]) + tag("clipPath", tag("path", d=body), id="wound") + group(line(wound, c["thread2"], 2.4, opacity=.75), clip_path="url(#wound)")
    spool += tag("rect", x=-54, y=-52, width=26, height=104, fill="#fff", opacity=.22) + tag("rect", x=22, y=-52, width=32, height=104, fill="#000", opacity=.14) + "".join(tag("rect", x=-68, y=y, width=136, height=22, rx=8, fill="#e2b77f") + tag("rect", x=-68, y=y + 13, width=136, height=9, rx=4, fill="#b98a50") for y in (-74, 50))
    return tuck(c, 620, 340, "A needle sews eight lines of code into the cloth and lies down. After that nothing moves.", moves, seams, put(498, 150, spool), group(put(0, 0, needle(-32)), class_="needle"), put(498, 270, stamp("about 200 lines", 146, "#2f49c9"), class_="rest"), seed=17)


PICTURES = [hero, pick, choose, tape, small]
START = {'pick': 1.4, 'small': 3}

if __name__ == "__main__":
    main(PICTURES, DAY, NIGHT, START)

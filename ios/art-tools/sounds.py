"""Cartoon sounds for animals that are quiet in real life (or have no recording yet).

Every sound is synthesized here from sine waves and noise, so they are original work.
Run:  python sounds.py OUTDIR   (needs numpy and ffmpeg)
"""
import subprocess, sys, wave
import numpy as np

R = 44100
rng = np.random.default_rng(7)


def t(sec):
    return np.arange(int(R * sec)) / R


def env(n, attack=0.01, release=0.08):
    e = np.ones(n)
    a, r = max(1, int(R * attack)), max(1, int(R * release))
    e[:a] = np.linspace(0, 1, a)
    e[-r:] *= np.linspace(1, 0, r)
    return e


def tone(freqs, amp=1.0, shape="sine"):
    """A tone that follows a list of frequencies (one per sample)."""
    phase = 2 * np.pi * np.cumsum(freqs) / R
    if shape == "saw":
        w = 2 * ((phase / (2 * np.pi)) % 1) - 1
        # soften the saw so it isn't harsh
        w = np.convolve(w, np.ones(6) / 6, mode="same")
    elif shape == "square":
        w = np.sign(np.sin(phase)) * 0.6
        w = np.convolve(w, np.ones(8) / 8, mode="same")
    else:
        w = np.sin(phase)
    return w * amp


def lowpass(x, k):
    return np.convolve(x, np.ones(k) / k, mode="same")


def gap(sec):
    return np.zeros(int(R * sec))


def place(out, x, at):
    i = int(R * at)
    end = min(len(out), i + len(x))
    out[i:end] += x[: end - i]


def bell(f, sec=0.5, amp=0.5):
    tt = t(sec)
    w = np.sin(2 * np.pi * f * tt) + 0.35 * np.sin(2 * np.pi * f * 2.76 * tt)
    return w * np.exp(-tt * 7) * amp * env(len(tt), 0.003, 0.02)


def bubble(f0, sec=0.09, amp=0.7):
    tt = t(sec)
    f = f0 * (1 + 2.2 * tt / sec)  # quick upward chirp: "blip"
    return tone(f) * np.exp(-tt * 18) * amp * env(len(tt), 0.004, 0.01)


# ---------- the animals ----------

def giraffe():
    """Slide whistle up as the long neck stretches, then a pop."""
    tt = t(1.1)
    f = 380 * (3.6 ** (tt / 1.1)) * (1 + 0.012 * np.sin(2 * np.pi * 6 * tt))
    x = tone(f, 0.7) * env(len(tt), 0.04, 0.06)
    out = np.zeros(int(R * 1.5))
    place(out, x, 0)
    place(out, bubble(500, 0.12, 0.9), 1.14)
    return out


def fish():
    """A little stream of bubbles: blub blub blub."""
    out = np.zeros(int(R * 1.3))
    for i, (at, f) in enumerate([(0, 420), (0.14, 520), (0.24, 380), (0.4, 600), (0.52, 460), (0.7, 680), (0.82, 540), (1.0, 760)]):
        place(out, bubble(f, 0.1, 0.8), at)
    return out


def octopus():
    """Wobbly, squishy bloops."""
    out = np.zeros(int(R * 1.4))
    for at, f0 in [(0, 300), (0.35, 240), (0.7, 330), (1.0, 220)]:
        tt = t(0.3)
        f = f0 * (1 + 0.5 * np.sin(2 * np.pi * 9 * tt)) * (1 + tt)
        place(out, tone(f, 0.75) * env(len(tt), 0.01, 0.12), at)
    return out


def turtle():
    """Slow and steady: tok... tok... tok on the shell."""
    out = np.zeros(int(R * 1.6))
    for at, f in [(0, 820), (0.5, 760), (1.0, 820)]:
        tt = t(0.18)
        knock = (np.sin(2 * np.pi * f * tt) + 0.5 * np.sin(2 * np.pi * f * 1.5 * tt)) * np.exp(-tt * 38)
        click = lowpass(rng.standard_normal(len(tt)), 3) * np.exp(-tt * 160) * 0.4
        place(out, (knock + click) * 0.9, at)
    return out


def rabbit():
    """Boing, boing: two springy hops."""
    out = np.zeros(int(R * 1.3))
    for at in (0, 0.55):
        tt = t(0.45)
        f = 160 + 520 * (tt / 0.45) + 40 * np.sin(2 * np.pi * 14 * tt)
        place(out, tone(f, 0.8) * np.exp(-tt * 3.5) * env(len(tt), 0.005, 0.05), at)
    return out


def ladybug():
    """Tiny wings buzzing, then a twinkle as she lands."""
    tt = t(0.8)
    buzz = tone(np.full(len(tt), 230.0), 0.45, "saw") * (0.6 + 0.4 * np.sin(2 * np.pi * 28 * tt))
    buzz *= env(len(tt), 0.05, 0.2)
    out = np.zeros(int(R * 1.4))
    place(out, buzz, 0)
    place(out, bell(1568, 0.5, 0.45), 0.82)
    place(out, bell(2093, 0.5, 0.4), 0.95)
    return out


def butterfly():
    """Soft, fluttery chimes going up."""
    out = np.zeros(int(R * 1.5))
    notes = [784, 988, 1175, 1568, 1319, 1760]
    for i, f in enumerate(notes):
        place(out, bell(f, 0.6, 0.5), i * 0.13)
    tt = t(len(out) / R)
    return out * (0.8 + 0.2 * np.sin(2 * np.pi * 11 * tt))


def shark():
    """Chomp, chomp! Two big bites with a splash."""
    out = np.zeros(int(R * 1.3))
    for at in (0, 0.45):
        tt = t(0.22)
        thud = np.sin(2 * np.pi * (150 - 200 * tt) * tt) * np.exp(-tt * 20)
        snap = lowpass(rng.standard_normal(len(tt)), 2) * np.exp(-tt * 90) * 0.6
        place(out, (thud + snap) * 0.9, at)
    tt = t(0.4)
    splash = lowpass(rng.standard_normal(len(tt)), 5) * np.exp(-tt * 8) * 0.35 * env(len(tt), 0.02, 0.1)
    place(out, splash, 0.85)
    return out


def penguin():
    """A honky little squawk, twice."""
    out = np.zeros(int(R * 1.3))
    for at, f0 in [(0, 520), (0.5, 600)]:
        tt = t(0.38)
        f = f0 * (1 + 0.25 * np.sin(np.pi * tt / 0.38)) * (1 + 0.02 * np.sin(2 * np.pi * 30 * tt))
        place(out, tone(f, 0.5, "saw") * env(len(tt), 0.02, 0.12), at)
    return out


def gorilla():
    """Thump-thump-thump-thump: a chest drum."""
    out = np.zeros(int(R * 1.5))
    for i in range(8):
        tt = t(0.2)
        f = 95 - 30 * tt / 0.2
        hit = np.sin(2 * np.pi * np.cumsum(np.full(len(tt), 1.0) * f) / R) * np.exp(-tt * 22)
        hit += lowpass(rng.standard_normal(len(tt)), 12) * np.exp(-tt * 60) * 0.3
        place(out, hit * (0.75 + 0.25 * (i % 2)), i * 0.14)
    return out


def panda():
    """Munch, munch, crunch: chewing leaves."""
    out = np.zeros(int(R * 1.4))
    for at in (0, 0.32, 0.64, 0.96):
        tt = t(0.2)
        crunch = lowpass(rng.standard_normal(len(tt)), 4) * (0.6 + 0.4 * (rng.random(len(tt)) > 0.7))
        crunch *= np.exp(-tt * 14) * env(len(tt), 0.005, 0.04)
        place(out, crunch * 0.7, at)
    return out


def penguin_slide():
    """Wheee! A slide whistle going down the ice, then a little splash."""
    tt = t(1.0)
    f = 1500 * (0.28 ** (tt / 1.0)) * (1 + 0.012 * np.sin(2 * np.pi * 6 * tt))
    out = np.zeros(int(R * 1.5))
    place(out, tone(f, 0.7) * env(len(tt), 0.03, 0.08), 0)
    tt = t(0.35)
    place(out, lowpass(rng.standard_normal(len(tt)), 5) * np.exp(-tt * 10) * 0.45 * env(len(tt), 0.01, 0.1), 1.05)
    return out


def turtle_wiggle():
    """A slow, wobbly wub-wub-wub."""
    tt = t(1.2)
    f = 260 * (1 + 0.35 * np.sin(2 * np.pi * 4 * tt))
    return tone(f, 0.7, "square") * (0.65 + 0.35 * np.sin(2 * np.pi * 4 * tt)) * env(len(tt), 0.03, 0.2)


def shark_swish():
    """Swish! A whoosh of water going past."""
    out = np.zeros(int(R * 1.3))
    for at, sec in [(0, 0.55), (0.6, 0.55)]:
        tt = t(sec)
        n = rng.standard_normal(len(tt))
        k = (3 + 14 * np.abs(np.sin(np.pi * tt / sec))).astype(int)
        w = np.array([n[max(0, i - kk):i + 1].mean() for i, kk in enumerate(k)])
        place(out, w * np.sin(np.pi * tt / sec) ** 2 * 1.4, at)
    return out


def zebra_gallop():
    """Clip-clop, clip-clop: running hooves."""
    out = np.zeros(int(R * 1.5))
    for beat in range(4):
        for j, off in enumerate((0, 0.09, 0.17)):
            tt = t(0.1)
            f = 900 if j % 2 == 0 else 700
            hit = (np.sin(2 * np.pi * f * tt) + 0.5 * np.sin(2 * np.pi * f * 1.6 * tt)) * np.exp(-tt * 60)
            place(out, hit * 0.8, beat * 0.34 + off)
    return out


def panda_tumble():
    """Roly-poly bonks going down, then a soft bump."""
    out = np.zeros(int(R * 1.4))
    for i, f0 in enumerate([520, 440, 370, 310, 260]):
        tt = t(0.16)
        f = f0 * (1 + 0.6 * tt / 0.16)
        place(out, tone(f, 0.7) * np.exp(-tt * 14) * env(len(tt), 0.004, 0.03), i * 0.15)
    tt = t(0.3)
    place(out, np.sin(2 * np.pi * (90 - 60 * tt) * tt) * np.exp(-tt * 14) * 0.9, 0.8)
    return out


def kangaroo_hop():
    """Boing, boing, boing: three big bouncy hops."""
    out = np.zeros(int(R * 1.5))
    for i, at in enumerate((0, 0.45, 0.9)):
        tt = t(0.4)
        f = 120 + 420 * (tt / 0.4) + 30 * np.sin(2 * np.pi * 12 * tt)
        place(out, tone(f, 0.8) * np.exp(-tt * 4) * env(len(tt), 0.005, 0.05), at)
    return out


def crocodile_snap():
    """SNAP! A big jaw clapping shut, twice."""
    out = np.zeros(int(R * 1.1))
    for at in (0, 0.5):
        tt = t(0.25)
        clack = (np.sin(2 * np.pi * 420 * tt) + 0.6 * np.sin(2 * np.pi * 980 * tt)) * np.exp(-tt * 45)
        crack = lowpass(rng.standard_normal(len(tt)), 2) * np.exp(-tt * 120)
        place(out, (clack + crack) * 0.8, at)
    return out


def dolphin_whistle():
    """Squeaky whistles going up and down, then clicks."""
    out = np.zeros(int(R * 1.6))
    for at, (a, b), sec in [(0, (1400, 2600), 0.35), (0.42, (2400, 1600), 0.3), (0.78, (1500, 2900), 0.4)]:
        tt = t(sec)
        f = a + (b - a) * (tt / sec) + 120 * np.sin(2 * np.pi * 7 * tt)
        place(out, tone(f, 0.45) * env(len(tt), 0.02, 0.06), at)
    for k in range(8):
        tt = t(0.012)
        place(out, lowpass(rng.standard_normal(len(tt)), 2) * np.exp(-tt * 300) * 0.6, 1.25 + k * 0.035)
    return out


def hippo_splash():
    """A deep belly-flop splash."""
    out = np.zeros(int(R * 1.4))
    tt = t(0.3)
    place(out, np.sin(2 * np.pi * (80 - 40 * tt) * tt) * np.exp(-tt * 10) * 0.9, 0)
    tt = t(1.1)
    n = rng.standard_normal(len(tt))
    splash = lowpass(n, 4) * np.exp(-tt * 4) * env(len(tt), 0.01, 0.2)
    place(out, splash * 0.8, 0.03)
    for at, f in [(0.4, 350), (0.6, 450), (0.75, 300), (0.95, 520)]:
        place(out, bubble(f, 0.1, 0.4), at)
    return out


def koala_snore():
    """Zzz: a slow, sleepy snore in and a whistle out, twice."""
    out = np.zeros(int(R * 2.2))
    for at in (0, 1.1):
        tt = t(0.55)
        rumble = lowpass(rng.standard_normal(len(tt)), 10) * (0.5 + 0.5 * np.sin(2 * np.pi * 28 * tt)) * np.sin(np.pi * tt / 0.55)
        place(out, rumble * 1.2, at)
        tt = t(0.4)
        place(out, tone(900 - 300 * tt / 0.4, 0.25) * np.sin(np.pi * tt / 0.4), at + 0.6)
    return out


def snail_slide():
    """A slow, wobbly slide that goes down and down."""
    tt = t(1.6)
    f = 700 * (0.55 ** (tt / 1.6)) * (1 + 0.05 * np.sin(2 * np.pi * 3 * tt))
    return tone(f, 0.6) * env(len(tt), 0.1, 0.3) * (0.7 + 0.3 * np.sin(2 * np.pi * 2 * tt))


def crab_click():
    """Click-click, click-click: two little claws."""
    out = np.zeros(int(R * 1.2))
    for at in (0, 0.12, 0.5, 0.62):
        tt = t(0.05)
        click = (np.sin(2 * np.pi * 2400 * tt) + lowpass(rng.standard_normal(len(tt)), 1) * 0.6) * np.exp(-tt * 140)
        place(out, click * 0.8, at)
    return out


def squirrel_crunch():
    """Crack! Then nibble-nibble-nibble."""
    out = np.zeros(int(R * 1.3))
    tt = t(0.12)
    place(out, (np.sin(2 * np.pi * 700 * tt) + lowpass(rng.standard_normal(len(tt)), 2)) * np.exp(-tt * 60) * 0.9, 0)
    for k in range(7):
        tt = t(0.07)
        nib = lowpass(rng.standard_normal(len(tt)), 3) * np.exp(-tt * 50) * env(len(tt), 0.003, 0.02)
        place(out, nib * 0.55, 0.3 + k * 0.12)
    return out


def flamingo_honk():
    """Honk, honk! A goosey little call."""
    out = np.zeros(int(R * 1.2))
    for at, f0 in [(0, 440), (0.42, 470)]:
        tt = t(0.32)
        f = f0 * (1 + 0.15 * np.sin(np.pi * tt / 0.32))
        place(out, tone(f, 0.5, "saw") * env(len(tt), 0.02, 0.1), at)
    return out


def seal_clap():
    """Clap-clap-clap! Flippers clapping."""
    out = np.zeros(int(R * 1.3))
    for k in range(5):
        tt = t(0.12)
        clap = lowpass(rng.standard_normal(len(tt)), 2) * np.exp(-tt * 55) + np.sin(2 * np.pi * 1100 * tt) * np.exp(-tt * 70) * 0.3
        place(out, clap * 0.9, k * 0.22)
    return out


SOUNDS = {
    "penguin-slide": penguin_slide, "turtle-wiggle": turtle_wiggle, "shark-swish": shark_swish,
    "gorilla-drum": gorilla, "ladybug-buzz": ladybug, "fish-bubbles": fish, "rabbit-boing": rabbit,
    "giraffe-munch": panda, "zebra-gallop": zebra_gallop, "octopus-bloop": octopus,
    "butterfly-flutter": butterfly, "panda-tumble": panda_tumble,
    "kangaroo-hop": kangaroo_hop, "crocodile-snap": crocodile_snap, "dolphin-whistle": dolphin_whistle,
    "hippo-splash": hippo_splash, "koala-snore": koala_snore, "snail-slide": snail_slide, "crab-click": crab_click,
    "squirrel-crunch": squirrel_crunch, "flamingo-honk": flamingo_honk, "seal-clap": seal_clap,
}


def save(name, x, outdir):
    x = x / (np.max(np.abs(x)) + 1e-9) * 0.85
    path = f"{outdir}/{name}.wav"
    with wave.open(path, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(R)
        w.writeframes((x * 32767).astype(np.int16).tobytes())
    mean = subprocess.run(["ffmpeg", "-hide_banner", "-i", path, "-af", "volumedetect", "-f", "null", "-"],
                          capture_output=True, text=True).stderr
    mean = float(mean.split("mean_volume:")[1].split("dB")[0])
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", path, "-af",
                    f"volume={-16 - mean:.1f}dB,alimiter=limit=0.89:level=false",
                    "-ac", "1", "-b:a", "96k", f"{outdir}/{name}.mp3"], check=True)


if __name__ == "__main__":
    out = sys.argv[1]
    for name, make in SOUNDS.items():
        save(name, make(), out)
        print(name)

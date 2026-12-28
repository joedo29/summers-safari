"""Records Pip's lines in Pip's voice. Needs an Apple silicon Mac with ffmpeg, uv and whisper.cpp.

1. Run the app once in the simulator with `-check YES`; it writes lines.json to its Documents folder.
2. In a folder outside the project:
     uv venv --python 3.12 env && uv pip install --python env/bin/python mlx-audio soundfile
3. env/bin/python <this file> <lines.json> <whisper model, such as ggml-base.en.bin>

Only new or changed lines are made, and files for lines no longer used are removed.
pip.wav is the voice to follow. It was designed from a written description with
Qwen3-TTS (Apache 2.0); it is not a recording or copy of a real child.
"""
import difflib, hashlib, json, pathlib, re, shutil, subprocess, sys, tempfile
import mlx.core as mx, numpy as np, soundfile as sf
from mlx_audio.tts.utils import load_model

HERE = pathlib.Path(__file__).resolve().parent
OUT = HERE.parent / "PipVoice"
SAID = "Hello! I'm Pip, the little shark! Do you want to play with me? Let's go find the animals. Wow, look! It's a baby lion! Yay, you found it!"
# How to say words the model would read wrongly. The file is still named after the original line.
SAY = [("“", ""), ("”", ""), ("ROAR", "roar"), ("E, I, E, I, O!", "Ee, eye, ee, eye, oh!")]
TAKES = 6

lines, whisper = json.load(open(sys.argv[1])), sys.argv[2]
name = lambda t: hashlib.sha256(t.encode()).hexdigest()[:16] + ".m4a"
NUMBERS = "one two three four five six seven eight".split()

def plain(s):
    for n, w in enumerate(NUMBERS, 1): s = re.sub(rf"\b{n}\b", w, s)
    return re.sub(r"[^a-z]", "", s.lower())

OUT.mkdir(exist_ok=True)
for old in OUT.glob("*.m4a"):
    if old.name not in {name(t) for t in lines}: old.unlink()
model = load_model("mlx-community/Qwen3-TTS-12Hz-1.7B-Base-bf16")
tmp = pathlib.Path(tempfile.mkdtemp())
report = []
# A second copy started with the word "backwards" meets the first one in the middle.
if "backwards" in sys.argv: lines.reverse()
for i, text in enumerate(lines):
    out = OUT / name(text)
    if out.exists(): continue
    spoken = text
    for a, b in SAY: spoken = spoken.replace(a, b)
    n, best = len(text.split()), None
    for take in range(TAKES):
        mx.random.seed(7 + take)
        parts = list(model.generate(text=spoken, ref_audio=str(HERE / "pip.wav"), ref_text=SAID, lang_code="english", max_tokens=60 + n * 16))
        audio, rate = np.concatenate([np.array(p.audio) for p in parts]), parts[0].sample_rate
        loud = np.flatnonzero(np.abs(audio) > 0.015)
        if not len(loud): continue
        audio = audio[max(0, loud[0] - rate // 20): loud[-1] + rate // 5]
        level = np.sqrt(np.mean(audio[np.abs(audio) > 0.02] ** 2))
        audio = np.tanh(audio * 0.16 / level)  # the same loudness for every line, without clipping
        audio[-rate // 20:] *= np.linspace(1, 0, rate // 20)
        sf.write(tmp / "a.wav", audio, rate)
        # A toddler needs time to follow: slow down hurried lines, keeping the pitch.
        pace = len(audio) / rate / (len(text) + 8)
        if pace < 0.048:
            subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", tmp / "a.wav", "-af", f"atempo={max(0.78, pace / 0.048):.3f}", tmp / "slow.wav"], check=True)
            shutil.move(tmp / "slow.wav", tmp / "a.wav")
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", tmp / "a.wav", "-c:a", "aac", "-b:a", "48k", tmp / "a.m4a"], check=True)
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", tmp / "a.wav", "-ar", "16000", "-af", "adelay=300,apad=pad_dur=0.8", tmp / "b.wav"], check=True)
        heard = subprocess.run(["whisper-cli", "-m", whisper, "-nt", "-np", "-f", tmp / "b.wav"], capture_output=True, text=True).stdout.strip()
        score = difflib.SequenceMatcher(None, plain(text), plain(heard)).ratio()
        seconds = len(audio) / rate
        # "B" and "D" sound alike, so a take where the letter's name isn't heard clearly loses to one where it is.
        letters = lambda t: set(re.findall(r"\b[A-Z]\b(?!')", t)) - ({"I", "A"} if "letter" not in t and "with" not in t else set())
        if letters(text) - set(re.findall(r"\b[A-Z]\b", heard)): score = min(score, 0.92) - 0.1
        # Rambling on or long gaps count against a take too.
        if seconds > 1.6 + n * 0.62: score -= 0.2
        if best is None or score > best[0]: best = (score, seconds, heard); shutil.copy(tmp / "a.m4a", out)
        if score >= 0.93: break
    report.append((round(best[0], 2), round(best[1], 1), text, best[2]))
    if i % 50 == 0: print(i, "of", len(lines), flush=True)
for r in sorted(report):
    if r[0] < 0.85: print(*r, sep=" | ")
print(len(list(OUT.glob("*.m4a"))), "files")

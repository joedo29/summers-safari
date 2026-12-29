#!/usr/bin/env python3
"""Stops a release if the two built apps don't match, or if something private or a video is in Hello Pip.

    store/check-apps.py SummersSafari.app HelloPip.app
"""
import hashlib, pathlib, plistlib, re, shutil, subprocess, sys, tempfile

root = pathlib.Path(__file__).resolve().parent.parent
family, store = map(pathlib.Path, sys.argv[1:3])
bad = []

# 1. The same lessons, pictures, sounds and voice. These folders are only for the family app;
#    `test.sh check` proves that no lesson in Hello Pip needs them.
FAMILY_ONLY = ("photos/", "Cute/")
MADE_BY_XCODE = ("_CodeSignature/", "SC_Info/", "embedded.mobileprovision", "Info.plist", "PkgInfo", "Assets.car")

def contents(app):
    out = {}
    for f in app.rglob("*"):
        name = str(f.relative_to(app))
        if f.is_file() and name != app.stem and not name.startswith(MADE_BY_XCODE) and not name.endswith(".debug.dylib"):
            out[name] = hashlib.sha256(f.read_bytes()).digest()
    return out

a, b = contents(family), contents(store)
for n in sorted(set(a) - set(b)):
    if not n.startswith(FAMILY_ONLY): bad.append(f"Hello Pip is missing {n}")
bad += [f"only Hello Pip has {n}" for n in sorted(set(b) - set(a))]
bad += [f"{n} is different in the two apps" for n in sorted(set(a) & set(b)) if a[n] != b[n]]
if len(b) < 2000: bad.append(f"Hello Pip has only {len(b)} files")

# 2. The same version, and the right names.
def info(app): return plistlib.loads((app / "Info.plist").read_bytes())
fi, si = info(family), info(store)
for k in ("CFBundleShortVersionString", "CFBundleVersion"):
    if fi[k] != si[k]: bad.append(f"the versions differ: {fi[k]} and {si[k]}")
if (fi["CFBundleIdentifier"], si["CFBundleIdentifier"]) != ("com.joedo29.summerssafari", "com.joedo29.hellopip"):
    bad.append("the apps are mixed up")

# 3. No video, web view or private detail in Hello Pip.
binary = store / store.stem
def unsigned(path):
    """The app without its signature: that names the Apple account here, and Apple's copy gets a different one."""
    with tempfile.TemporaryDirectory() as d:
        copy = shutil.copy(path, d)
        subprocess.run(["codesign", "--remove-signature", copy], check=True)
        return pathlib.Path(copy).read_bytes()
# Every run of readable letters in the file (the `strings` tool skips some parts).
words = "\n".join(m.decode() for m in re.findall(rb"[ -~]{6,}", unsigned(binary)))
libs = subprocess.run(["otool", "-L", binary], capture_output=True, text=True, check=True).stdout
PRIVATE = re.compile(r"\bsummer\b|[\w.+-]+@[\w-]+\.[a-z]{2,}", re.I)
VIDEO = re.compile(r"youtu\.be|youtube\.com|youtube-nocookie|VideoPage|WKWebView", re.I)
if "WebKit" in libs: bad.append("Hello Pip has a web view")
bad += [f"a video is in Hello Pip: {m}" for m in sorted(set(VIDEO.findall(words)))]
texts = {"the app": words, "Info.plist": repr(si)}
texts |= {n: (store / n).read_text(errors="ignore") for n in b if n.endswith((".json", ".strings", ".txt"))}

# Swift hides short words inside the code, where that search can't see them, so read the source too:
# only the parts that are in Hello Pip, and only what's between quotes.
def in_store(path):
    keep, on = [], [True]
    for line in path.read_text().splitlines():
        s = line.strip()
        if s.startswith("#if"):
            c = s[3:].strip()
            on.append({"STORE": True, "!STORE": False, "DEBUG": False, "!DEBUG": True}.get(c, True))
        elif s.startswith("#else"): on[-1] = not on[-1]
        elif s.startswith("#endif"): on.pop()
        elif all(on) and not s.startswith("//"): keep.append(line)
    return "\n".join(keep)

for f in sorted((root / "SummersSafari").rglob("*.swift")):
    if f.name == "VideoPage.swift": continue
    code = in_store(f)
    quoted = "\n".join(re.findall(r'"(?:\\.|[^"\\\n])*"', code))
    texts[f.name] = quoted
    if m := re.search(r"import WebKit|URLSession|WKWebView", code): bad.append(f"{f.name} uses the internet: {m[0]}")
    for url in re.findall(r"https?://[^\"\s]+", quoted):
        if not url.startswith("https://www.soldiertomillionaire.com/apps/hello-pip"): bad.append(f"{f.name} links to {url}")
for name, text in texts.items():
    bad += [f"a private detail is in {name}: {m}" for m in sorted(set(PRIVATE.findall(text)))]

for line in bad[:40]: print("STOP:", line)
if len(bad) > 40: print(f"...and {len(bad) - 40} more")
if not bad: print(f"Both apps match ({len(b)} shared files, version {si['CFBundleShortVersionString']}, build {si['CFBundleVersion']}), and Hello Pip has no videos or private details.")
sys.exit(bool(bad))

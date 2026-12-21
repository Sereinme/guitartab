"""Compile regression fixtures, verify diagnostics, then exercise the ZIP in isolation."""
from pathlib import Path
import re
import subprocess
import sys
from tempfile import TemporaryDirectory
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
TYPST = ["typst", "compile", "--ignore-system-fonts"]
PREFIX = '#import "lib.typ": *\n#let n = (string: 1, fret: 5)\n#let b = (notes: (n,))\n'
# Each diagnostic is specific to the intended failure, including its data path.
BAD = [
    ('#validate-note(42)', 'expected note dictionary'),
    ('#tab-line(notes: ((notes: ((string: 7, fret: 0),)),))', 'measure 1, beat 1, note 1: string must be 1-6'),
    ('#tab-line(notes: ((notes: (n,n)),))', 'measure 1, beat 1, note 2: duplicate string'),
    ('#validate-note((string: 2, fret: -2))', 'invalid fret'),
    ('#tab-line(notes: (b + (duration: "3"),))', 'measure 1, beat 1: invalid duration'),
    ('#tab-line(notes: (b + (dots: 3),))', 'dots must be'),
    ('#tab-score(time: (4,3))', 'time must be'),
    ('#tab-score(measures-per-line: 0)', 'measures-per-line must be positive'),
    ('#tab-line(capo: -1)', 'capo must be'),
    ('#tab-line(mode: "staff")', 'mode must be'),
    ('#tab-line(notes: (b,), strict: true)', 'measure 1: duration 96 ticks, expected 384'),
    ('#tab-line(notes: (b,)*5, strict:true, partial:true)', 'duration 480 ticks, expected 384'),
    ('#tab-line(notes: (b + (tuplet:(3,2)),b))', 'invalid tuplet group'),
    ('#tab-line(notes: (b + (tuplet:(3,2)), b + (tuplet:(3,2)),b,b))', 'beat 2: invalid tuplet group'),
    ('#tab-line(notes: (b + (tuplet:(3,2)),b,b + (dots:1)))', 'unequal tuplet durations'),
    ('#tab-line(notes: ((notes:(n + (tie:true),)),(notes:())))', 'invalid tie target'),
    ('#tab-line(notes: ((notes:(n + (techniques:(slide-up:true),),)),))', 'invalid slide-up target'),
    ('#tab-line(mode:"both",tuning:tunings.standard)', 'tuning string 6 needs an octave'),
    ('#tab-line(tuning:"typo")', 'unknown tuning'),
    ('#block(width:12pt,tab-line(notes:(b,)))', 'measure 1: minimum width'),
    ('#validate-note(n + (techniques: (harmonic: "unknown"),))', 'invalid harmonic'),
    ('#tab-line(notes: ((notes: (n + (fret: 6, techniques: (harmonic: "natural")),)),))', 'unsupported natural harmonic node'),
    ('#tab-line(notes: ((notes: (n + (fret: "x", techniques: (harmonic: "artificial")),)),))', 'dead note has no'),
    ('#tab-line(notes: ((notes: (n + (fret: "x", techniques: (bend: "full")),)),))', 'dead note has no'),
    ('#validate-note(n + (techniques: (bend: ((0,0), (4,1), (4,0), (12,1))),))', 'invalid bend point'),
    ('#validate-note(n + (techniques: (bend: ((1,0), (12,1))),))', 'positions 0 to 12'),
    ('#validate-note(n + (techniques: (bend: ((0,0), (11,1))),))', 'positions 0 to 12'),
    ('#tab-line(notes: ((notes: (n + (techniques: (hammer-on: true)),)), b))', 'wrong hammer-on direction'),
    ('#tab-line(notes: ((notes: (n + (techniques: (slide-up: true)),)), (notes: (n + (fret: 4),))))', 'wrong slide-up direction'),
    ('#tab-line(notes: ((notes: (n + (tie: true),)), (notes: (n + (techniques: (harmonic: "natural")),))))', 'harmonic changes across a tie'),
    ('#gp-score(measures-per-line: 0)', 'measures-per-line must be positive'),
    ('#block(width: 10pt, gp-score(measures: ((beats: (b,)),)))', 'minimum width exceeds available space'),
    ('#gp-book((title: "Study", measures: (), capo: -1))', 'capo must be a non-negative integer'),
    ('#gp-book((title: "Study", measures: ((beats: (b,)*4),)), pages: ((),))', 'nonempty array of system starts'),
    ('#gp-book((title: "Study", measures: ((beats: (b,)*4),)), pages: ((1, "2"),))', 'nonempty array of system starts'),
    ('#gp-book((title: "Study", measures: ((beats: (b,)*4),)), pages: ((2,),))', 'system starts must increase'),
    ('#gp-book((title: "Study", measures: ((beats: (b,)*4),)*2), pages: ((1,), (1,)))', 'system starts must increase'),
    ('#gp-book((title: "Study", measures: ((beats: (b,)*4),)*20), pages: ((1,),))', 'too wide for the page'),
    ('#gp-book((title: "Study", measures: ((beats: (b,)*4),)*10), pages: (range(1,11),))', 'insufficient vertical space'),
]


def compile_score(directory, source, target, *options, expected=None):
    command = TYPST + list(options) + ["-", str(target)]
    result = subprocess.run(command, cwd=directory, text=True, input=source,
                            capture_output=True, timeout=60)
    if expected is None:
        if result.returncode or result.stderr:
            raise RuntimeError(f"{target.name}: {result.stderr}")
    elif result.returncode == 0 or expected not in result.stderr:
        raise RuntimeError(f"Expected {expected!r} for {source}\n{result.stderr}")


def run(temp):
    subprocess.run(["typst", "--version"], check=True)
    fixtures = [ROOT / "examples/low-water.typ", ROOT / "tests/core.typ", ROOT / "tests/edge.typ", ROOT / "tests/articulations.typ"]
    fixtures += sorted(set((ROOT / "examples").glob("*.typ")) - set(fixtures))
    if (ROOT / "local-scores/lead.json").is_file():
        fixtures.append(ROOT / "demo.typ")
    fixtures += sorted((ROOT / "tests/legacy").glob("*.typ"))
    study = ROOT / "examples/articulations.typ"
    for i, path in enumerate(fixtures):
        command = TYPST + ["--root", str(ROOT), str(path), str(temp / f"case-{i}-{{p}}.svg")]
        result = subprocess.run(command, capture_output=True, text=True, timeout=60, cwd=ROOT)
        if result.returncode or result.stderr:
            raise RuntimeError(f"{path}: {result.stderr}")
        if path == study and len(list(temp.glob(f"case-{i}-*.svg"))) != 1:
            raise RuntimeError("Expected all six articulation studies on one page")
        print("OK", path.relative_to(ROOT))
    if len(list(temp.glob("case-0-*.svg"))) != 2:
        raise RuntimeError("Expected a two-page song with embedded fonts")
    for source, diagnostic in BAD:
        compile_score(ROOT, PREFIX + source, temp / "negative.pdf", expected=diagnostic)
    print(f"OK {len(BAD)} diagnostic cases")
    # Use a fresh package root. Neither a previous installation nor a checkout
    # relative import can make a missing file in the distribution pass.
    subprocess.run([sys.executable, ROOT / "scripts/package.py", temp], check=True, capture_output=True)
    with ZipFile(next(temp.glob("fretloom-*.zip"))) as package:
        if any("local-scores/" in path or path.lower().endswith((".gp5", ".gp", ".json", ".pdf", ".mp3"))
               for path in package.namelist()):
            raise RuntimeError("Private score data in package")
        package.extractall(temp / "packages/local")
    installed = next((temp / "packages/local/fretloom").iterdir())
    for path in sorted((installed / "examples").glob("*.typ")):
        source = path.read_text().replace('"../lib.typ"', f'"@local/fretloom:{installed.name}"')
        compile_score(temp, source, temp / f"example-{path.stem}.pdf", "--package-path", "packages")
        if path.name == study.name:
            compile_score(temp, source, temp / "study-{p}.svg", "--package-path", "packages")
            pages = list(temp.glob("study-*.svg"))
            if len(pages) != 1 or pages[0].read_bytes() != (temp / f"case-{fixtures.index(study)}-1.svg").read_bytes():
                raise RuntimeError("Installed gp-book study differs from the checkout")
    print("OK installed examples")
    snippets = re.findall(r"```typst\n(.*?)```", (installed / "README.md").read_text(), re.S)
    if not snippets:
        raise RuntimeError("No README examples")
    for i, snippet in enumerate(snippets):
        compile_score(temp, snippet, temp / f"readme-{i}.pdf", "--package-path", "packages")
    print(f"OK {len(snippets)} installed README examples")
    demo = (installed / "demo.typ").read_text().replace('"lib.typ"', f'"@local/fretloom:{installed.name}"')
    compile_score(temp, demo, temp / "installed-{p}.svg", "--package-path", "packages")
    for page in (1, 2):
        if (temp / f"installed-{page}.svg").read_bytes() != (temp / f"case-0-{page}.svg").read_bytes():
            raise RuntimeError(f"Package and checkout differ on page {page}")
    print("OK identical installed and checkout renders")

    # Isolate the public package so a local install cannot mask an incorrect import.
    public = temp / "universe"
    subprocess.run([sys.executable, ROOT / "scripts/package.py", "--universe", public], check=True)
    preview = public / "packages/preview/fretloom" / installed.name
    allowed = {"lib.typ", "LICENSE", "README.md", "typst.toml",
               "examples/articulations.typ", "examples/low-water.typ"}
    allowed.update("src/" + p.name for p in (ROOT / "src").glob("*.typ"))
    files = {p.relative_to(preview).as_posix() for p in preview.rglob("*") if p.is_file()}
    if files != allowed:
        raise RuntimeError(f"Unexpected Universe file set: {files ^ allowed}")
    for name in files:
        source = (preview / name).read_text()
        if "@local/" in source or "local-scores/" in source:
            raise RuntimeError(f"Local dependency in {name}")
    examples = re.findall(r"```typst\n(.*?)```", (preview / "README.md").read_text(), re.S)
    if len(examples) != len(snippets):
        raise RuntimeError("Missing Universe README example")
    for i, snippet in enumerate(examples):
        compile_score(public, snippet, temp / f"universe-{i}.pdf", "--package-path", "packages")
    for path in (preview / "examples").glob("*.typ"):
        compile_score(public, path.read_text(), temp / f"{path.stem}-{{p}}.svg", "--package-path", "packages")
        reference = temp.glob(f"case-{fixtures.index(ROOT / 'examples' / path.name)}-*.svg")
        actual = temp.glob(f"{path.stem}-*.svg")
        if [p.read_bytes() for p in sorted(reference)] != [p.read_bytes() for p in sorted(actual)]:
            raise RuntimeError(f"Universe and checkout differ on {path.name}")
    print("OK Universe README, package contents and identical study renders")


if __name__ == "__main__":
    with TemporaryDirectory() as temp:
        run(Path(temp))

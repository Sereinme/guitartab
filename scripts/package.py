"""Build a local installation ZIP or stage a Typst Universe submission."""
import argparse
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo
import re

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = (ROOT / "typst.toml").read_text()
NAME = re.search(r'^name = "([^"]+)"', MANIFEST, re.M)[1]
VERSION = re.search(r'^version = "([^"]+)"', MANIFEST, re.M)[1]
SPEC = f"{NAME}:{VERSION}"


def build(directory):
    directory.mkdir(parents=True, exist_ok=True)
    archive = directory / f"{NAME}-{VERSION}.zip"
    files = ["lib.typ", "typst.toml", "README.md", "LICENSE", "CHANGELOG.md", "demo.typ"]
    for folder in ("src", "examples"):
        files.extend(sorted(p.relative_to(ROOT).as_posix() for p in (ROOT / folder).glob("*.typ")))
    with ZipFile(archive, "w") as package:
        for name in files:
            entry = ZipInfo(f"{NAME}/{VERSION}/{name}")
            entry.external_attr = 0o100644 << 16
            # A checkout may point its demo at a private practice part.
            if name == "demo.typ":
                data = (ROOT / "examples/low-water.typ").read_bytes().replace(b'"../lib.typ"', b'"lib.typ"')
            else:
                data = (ROOT / name).read_bytes()
            package.writestr(entry, data, compress_type=ZIP_DEFLATED)
    return archive


def stage_universe(directory):
    # Stage only library files and the two original scores linked in the README.
    dest = directory / "packages" / "preview" / NAME / VERSION
    preview = f"@preview/{SPEC}"
    readme = (ROOT / "README.md").read_text()
    intro = readme[:readme.index("## Local installation")]
    usage = readme[readme.index("## A first phrase"):readme.index("### Upgrading from")]
    lead = readme[readme.index("## Lead guitar"):readme.index("### Local GP5 practice part")]
    readme = intro + usage + lead + "## License\n\n[MIT license](LICENSE)\n"
    files = {
        "README.md": readme.replace(f"@local/{SPEC}", preview),
        "lib.typ": (ROOT / "lib.typ").read_text().replace(f"@local/{SPEC}", preview),
        "LICENSE": (ROOT / "LICENSE").read_text(),
        "typst.toml": re.sub(r"^exclude = .*", 'exclude = ["/examples/**"]', MANIFEST, flags=re.M),
    }
    for path in (ROOT / "src").glob("*.typ"):
        files[f"src/{path.name}"] = path.read_text()
    for name in ("articulations.typ", "low-water.typ"):
        source = (ROOT / "examples" / name).read_text()
        files[f"examples/{name}"] = source.replace('"../lib.typ"', f'"{preview}"')
    # Refuse to mix a submission with stale files from an earlier build.
    dest.mkdir(parents=True, exist_ok=False)
    for name, content in files.items():
        path = dest / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content)
    return dest


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", nargs="?", type=Path, default=ROOT / "output" / "release")
    parser.add_argument("--universe", action="store_true", help="Stage packages/preview in a new directory")
    args = parser.parse_args()
    print(stage_universe(args.directory) if args.universe else build(args.directory))

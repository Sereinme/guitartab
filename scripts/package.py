"""Create a reproducible local Typst package, suitable for unzipping under local/."""
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
VERSION = re.search(r'^version = "([^"]+)"', (ROOT / "typst.toml").read_text(), re.M)[1]


def build(directory):
    directory.mkdir(parents=True, exist_ok=True)
    archive = directory / f"guitartab-{VERSION}.zip"
    files = ["lib.typ", "typst.toml", "README.md", "LICENSE", "CHANGELOG.md", "demo.typ"]
    for folder in ("src", "examples"):
        files.extend(sorted(p.relative_to(ROOT).as_posix() for p in (ROOT / folder).glob("*.typ")))
    with ZipFile(archive, "w") as package:
        for name in files:
            entry = ZipInfo(f"guitartab/{VERSION}/{name}")
            entry.external_attr = 0o100644 << 16
            # A checkout may point its demo at a private practice part.
            if name == "demo.typ":
                data = (ROOT / "examples/low-water.typ").read_bytes().replace(b'"../lib.typ"', b'"lib.typ"')
            else:
                data = (ROOT / name).read_bytes()
            package.writestr(entry, data, compress_type=ZIP_DEFLATED)
    return archive


if __name__ == "__main__":
    print(build(Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "output" / "release"))

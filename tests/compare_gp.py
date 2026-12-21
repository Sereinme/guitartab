"""Compare tab-only vector PDFs from Guitar Pro 5 and gp-score on the same material.

Run with uv run --with pymupdf python tests/compare_gp.py GP.pdf TYPST.pdf.
Only geometry and measure numbers are reported. No reference data is stored.
"""
import argparse
from pathlib import Path

import pymupdf


def systems(page):
    starts = []
    for block in page.get_text("dict")["blocks"]:
        for line in block.get("lines", []):
            for span in line["spans"]:
                x, y = span["origin"]
                if x < 38 and abs(span["size"] - 6) < 0.1 and span["text"].strip().isdigit():
                    starts.append((y, int(span["text"])))
    rules = sorted(
        (r.y0, r.x0, r.x1)
        for path in page.get_drawings()
        for r in [path["rect"]]
        if r.height < 0.1 and r.width > 45 and abs(r.x0 - 28.5) < 0.1
        and abs((path["width"] or 0) - 0.75) < 0.01
    )
    if not starts or len(rules) != 6 * len(starts):
        raise ValueError(f"Page {page.number + 1} needs six vector lines and one number per system")
    for i, (label_y, number) in enumerate(sorted(starts)):
        staff = rules[6 * i:6 * i + 6]
        if abs(staff[0][0] - label_y) > 8:
            raise ValueError(f"Cannot locate bar {number} above its staff")
        yield number, staff


def compare(reference, candidate, pages):
    offsets = []
    intervals = []
    widths = []
    for i in range(pages):
        ref = list(systems(reference[i]))
        trial = list(systems(candidate[i]))
        starts = [n for n, _ in ref]
        actual = [n for n, _ in trial]
        if starts != actual:
            raise ValueError(f"Page {i + 1} system starts differ: {starts} vs {actual}")
        for (_, a), (_, b) in zip(ref, trial):
            offsets.append(abs(a[0][0] - b[0][0]))
            for left, right in zip(a, b):
                widths.append(abs((left[2] - left[1]) - (right[2] - right[1])))
            for j in range(1, 6):
                intervals.append(abs((a[j][0] - a[j - 1][0]) - (b[j][0] - b[j - 1][0])))
        print(f"Page {i + 1} matched system starts {starts}")
    print(f"{len(offsets)} systems. Maximum absolute differences in pt")
    print(f"Top string y {max(offsets):.3f}, width {max(widths):.3f}, string spacing {max(intervals):.3f}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reference", type=Path)
    parser.add_argument("candidate", type=Path)
    parser.add_argument("--pages", type=int, help="Compare only the first N pages")
    args = parser.parse_args()
    with pymupdf.open(args.reference) as ref, pymupdf.open(args.candidate) as trial:
        if args.pages is None and len(ref) != len(trial):
            parser.error(f"Page counts differ: {len(ref)} and {len(trial)}")
        count = len(ref) if args.pages is None else args.pages
        if not 1 <= count <= min(len(ref), len(trial)):
            parser.error("Invalid page range")
        compare(ref, trial, count)


if __name__ == "__main__":
    main()

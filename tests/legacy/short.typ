// guitartab demo — compile with: typst compile examples/demo.typ

#import "../../lib.typ": *

// ── Chord diagrams ──

#chord-diagram(name: "C", fingers: ("x", 3, 2, 0, 1, 0))
#chord-diagram(name: "Am", fingers: ("x", 0, 2, 2, 1, 0))
#chord-diagram(name: "G", fingers: (3, 2, 0, 0, 0, 3))
#chord-diagram(
  name: "F",
  fingers: (1, 3, 3, 2, 1, 1),
)

// ── Single-line tab ──

#tab-line(
  notes: (
    (notes: ((string: 5, fret: 0), (string: 4, fret: 2)), duration: "4"),
    (notes: ((string: 3, fret: 2),), duration: "4"),
    (notes: ((string: 2, fret: 1),), duration: "4"),
    (notes: ((string: 1, fret: 0),), duration: "4"),
  ),
)

// ── Multi-measure tab score ──

#tab-score(
  measures: (
    (beats: (
      (notes: ((string: 6, fret: 0),), duration: "4"),
      (notes: ((string: 5, fret: 2),), duration: "4"),
      (notes: ((string: 4, fret: 2),), duration: "4"),
      (notes: ((string: 3, fret: 2),), duration: "4"),
    )),
    (beats: (
      (notes: ((string: 5, fret: 0),), duration: "4"),
      (notes: ((string: 4, fret: 2),), duration: "4"),
      (notes: ((string: 3, fret: 2),), duration: "4"),
      (notes: ((string: 2, fret: 0),), duration: "4"),
    )),
  ),
  measures-per-line: 2,
)

// ── Tab with techniques ──

#tab-line(
  notes: (
    (notes: ((string: 3, fret: 5),), duration: "8"),
    (
      notes: ((string: 3, fret: 7),),
      duration: "8",
      techniques: (hammer-on: true),
    ),
    (notes: ((string: 3, fret: 5),), duration: "8"),
    (
      notes: ((string: 3, fret: 7),),
      duration: "8",
      techniques: (pull-off: true),
    ),
  ),
)

// ── Tab with slide ──

#tab-line(
  notes: (
    (notes: ((string: 4, fret: 5),), duration: "4"),
    (
      notes: ((string: 4, fret: 7),),
      duration: "4",
      techniques: (slide-up: true),
    ),
    (notes: ((string: 4, fret: 5),), duration: "4"),
    (
      notes: ((string: 4, fret: 3),),
      duration: "4",
      techniques: (slide-down: true),
    ),
  ),
)
